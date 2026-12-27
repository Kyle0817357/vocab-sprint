import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'models.dart';
import 'vocab_store.dart';

Future<void> initDatabaseFactory() async {
  if (kIsWeb) {
    return;
  }
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

class SqliteVocabStore implements VocabStore {
  SqliteVocabStore({this.databasePath});

  final String? databasePath;
  Database? _db;

  Database get db {
    final database = _db;
    if (database == null) {
      throw StateError('Database is not initialized');
    }
    return database;
  }

  @override
  Future<void> init() async {
    await initDatabaseFactory();
    final path = databasePath ?? await _defaultPath();
    _db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (database, version) async {
          await _createSchema(database);
        },
        onUpgrade: (database, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await database.execute('ALTER TABLE words ADD COLUMN unit INTEGER');
            await database.execute('ALTER TABLE words ADD COLUMN group_no INTEGER');
          }
        },
      ),
    );
  }

  Future<void> _createSchema(Database database) async {
    await database.execute('''
      CREATE TABLE banks (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        source TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE words (
        id TEXT PRIMARY KEY,
        bank_id TEXT NOT NULL,
        english TEXT NOT NULL,
        chinese TEXT NOT NULL,
        phonetic TEXT,
        audio TEXT,
        tag TEXT,
        sort_order INTEGER NOT NULL,
        unit INTEGER,
        group_no INTEGER
      )
    ''');
    await database.execute('''
      CREATE TABLE word_states (
        word_id TEXT PRIMARY KEY,
        mastery TEXT NOT NULL,
        srs_stage INTEGER NOT NULL,
        next_review_at INTEGER,
        error_count INTEGER NOT NULL,
        last_reviewed_at INTEGER,
        learned_at INTEGER
      )
    ''');
    await database.execute('''
      CREATE TABLE meta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE review_checkins (
        day TEXT PRIMARY KEY
      )
    ''');
  }

  Future<String> _defaultPath() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      final dir = await getApplicationSupportDirectory();
      return p.join(dir.path, 'vocab_sprint.db');
    }
    final dir = await getDatabasesPath();
    return p.join(dir, 'vocab_sprint.db');
  }

  @override
  Future<List<WordBank>> listBanks() async {
    final rows = await db.query('banks', orderBy: 'created_at ASC');
    return [
      for (final row in rows)
        WordBank(
          id: row['id']! as String,
          name: row['name']! as String,
          source: row['source']! as String,
          createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
        ),
    ];
  }

  @override
  Future<WordBank?> getBank(String id) async {
    final rows = await db.query('banks', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    final row = rows.first;
    return WordBank(
      id: row['id']! as String,
      name: row['name']! as String,
      source: row['source']! as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
    );
  }

  @override
  Future<void> upsertBank(WordBank bank, List<VocabWord> words) async {
    await db.transaction((txn) async {
      await txn.insert(
        'banks',
        {
          'id': bank.id,
          'name': bank.name,
          'source': bank.source,
          'created_at': bank.createdAt.millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete('words', where: 'bank_id = ?', whereArgs: [bank.id]);
      for (var i = 0; i < words.length; i++) {
        final word = words[i].copyWith(bankId: bank.id, order: i);
        await txn.insert('words', word.toMap());
      }
    });
    final active = await activeBankId();
    if (active == null) {
      await setActiveBankId(bank.id);
    }
  }

  @override
  Future<void> deleteBank(String id) async {
    final words = await wordsForBank(id);
    await db.transaction((txn) async {
      await txn.delete('banks', where: 'id = ?', whereArgs: [id]);
      await txn.delete('words', where: 'bank_id = ?', whereArgs: [id]);
      for (final word in words) {
        await txn.delete('word_states', where: 'word_id = ?', whereArgs: [word.id]);
      }
    });
    final active = await activeBankId();
    if (active == id) {
      final remaining = await listBanks();
      if (remaining.isEmpty) {
        await db.delete('meta', where: 'key = ?', whereArgs: ['active_bank_id']);
      } else {
        await setActiveBankId(remaining.first.id);
      }
    }
  }

  @override
  Future<List<VocabWord>> wordsForBank(String bankId) async {
    final rows = await db.query(
      'words',
      where: 'bank_id = ?',
      whereArgs: [bankId],
      orderBy: 'sort_order ASC',
    );
    return [for (final row in rows) VocabWord.fromMap(row)];
  }

  @override
  Future<List<VocabWord>> allWords() async {
    final rows = await db.query('words', orderBy: 'bank_id ASC, sort_order ASC');
    return [for (final row in rows) VocabWord.fromMap(row)];
  }

  Future<String?> _meta(String key) async {
    final rows = await db.query('meta', where: 'key = ?', whereArgs: [key]);
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> _setMeta(String key, String value) async {
    await db.insert(
      'meta',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<String?> activeBankId() => _meta('active_bank_id');

  @override
  Future<void> setActiveBankId(String id) => _setMeta('active_bank_id', id);

  @override
  Future<StudyMode> studyMode() async {
    final value = await _meta('study_mode');
    return StudyMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => StudyMode.selfStudy,
    );
  }

  @override
  Future<void> setStudyMode(StudyMode mode) => _setMeta('study_mode', mode.name);

  @override
  Future<Map<String, WordState>> loadStates() async {
    final rows = await db.query('word_states');
    return {
      for (final row in rows) row['word_id']! as String: WordState.fromMap(row),
    };
  }

  @override
  Future<void> saveState(WordState state) async {
    await db.insert(
      'word_states',
      state.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> saveStates(Iterable<WordState> states) async {
    final batch = db.batch();
    for (final state in states) {
      batch.insert(
        'word_states',
        state.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> addStudyDuration(Duration duration) async {
    final current = await totalStudyDuration();
    await _setMeta(
      'study_duration_ms',
      (current + duration).inMilliseconds.toString(),
    );
  }

  @override
  Future<Duration> totalStudyDuration() async {
    final value = await _meta('study_duration_ms');
    return Duration(milliseconds: int.tryParse(value ?? '') ?? 0);
  }

  @override
  Future<void> setStudyDuration(Duration duration) async {
    await _setMeta('study_duration_ms', duration.inMilliseconds.toString());
  }

  @override
  Future<void> recordReviewCheckin(DateTime day) async {
    await db.insert(
      'review_checkins',
      {'day': dayKey(day)},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<Set<String>> reviewCheckinDays() async {
    final rows = await db.query('review_checkins');
    return {for (final row in rows) row['day']! as String};
  }

  @override
  Future<void> replaceReviewCheckins(Iterable<String> days) async {
    await db.delete('review_checkins');
    final batch = db.batch();
    for (final day in days) {
      batch.insert(
        'review_checkins',
        {'day': day},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<SpeechSettings> speechSettings() async {
    final rate = double.tryParse(await _meta('speech_rate') ?? '') ?? 1.0;
    final autoPlay = (await _meta('auto_play_on_reveal')) == '1';
    return SpeechSettings(
      rate: rate.clamp(0.6, 1.2),
      autoPlayOnReveal: autoPlay,
    );
  }

  @override
  Future<void> setSpeechSettings(SpeechSettings settings) async {
    await _setMeta('speech_rate', settings.rate.clamp(0.6, 1.2).toString());
    await _setMeta('auto_play_on_reveal', settings.autoPlayOnReveal ? '1' : '0');
  }

  @override
  Future<BackupSnapshot> exportBackup(DateTime now) async {
    return BackupSnapshot(
      exportedAt: now,
      activeBankId: await activeBankId(),
      studyMode: await studyMode(),
      studyDuration: await totalStudyDuration(),
      speechSettings: await speechSettings(),
      reviewCheckins: (await reviewCheckinDays()).toList()..sort(),
      banks: await listBanks(),
      words: await allWords(),
      states: (await loadStates()).values.toList(),
    );
  }

  @override
  Future<void> restoreBackup(BackupSnapshot snapshot) async {
    await db.transaction((txn) async {
      await txn.delete('word_states');
      await txn.delete('words');
      await txn.delete('banks');
      await txn.delete('review_checkins');
      for (final bank in snapshot.banks) {
        await txn.insert('banks', {
          'id': bank.id,
          'name': bank.name,
          'source': bank.source,
          'created_at': bank.createdAt.millisecondsSinceEpoch,
        });
      }
      for (final word in snapshot.words) {
        await txn.insert('words', word.toMap());
      }
      for (final state in snapshot.states) {
        await txn.insert('word_states', state.toMap());
      }
      for (final day in snapshot.reviewCheckins) {
        await txn.insert('review_checkins', {'day': day});
      }
    });
    if (snapshot.activeBankId != null) {
      await setActiveBankId(snapshot.activeBankId!);
    }
    await setStudyMode(snapshot.studyMode);
    await setStudyDuration(snapshot.studyDuration);
    await setSpeechSettings(snapshot.speechSettings);
  }
}
