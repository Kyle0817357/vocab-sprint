import 'dart:convert';

import '../data/models.dart';

class BackupCodec {
  const BackupCodec();

  String encode(BackupSnapshot snapshot) {
    return const JsonEncoder.withIndent('  ').convert(toMap(snapshot));
  }

  Map<String, Object?> toMap(BackupSnapshot snapshot) {
    return {
      'format': BackupSnapshot.formatId,
      'version': BackupSnapshot.version,
      'exportedAt': snapshot.exportedAt.toIso8601String(),
      'activeBankId': snapshot.activeBankId,
      'studyMode': snapshot.studyMode.name,
      'studyDurationMs': snapshot.studyDuration.inMilliseconds,
      'speechRate': snapshot.speechSettings.rate,
      'autoPlayOnReveal': snapshot.speechSettings.autoPlayOnReveal,
      'reviewCheckins': snapshot.reviewCheckins,
      'banks': [
        for (final bank in snapshot.banks)
          {
            'id': bank.id,
            'name': bank.name,
            'source': bank.source,
            'createdAt': bank.createdAt.toIso8601String(),
          },
      ],
      'words': [for (final word in snapshot.words) word.toMap()],
      'states': [for (final state in snapshot.states) state.toMap()],
    };
  }

  BackupSnapshot decode(String content) {
    final trimmed = _stripBom(content).trim();
    late final Object? decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException catch (error) {
      throw FormatException('备份文件不是有效 JSON：${error.message}');
    }
    if (decoded is! Map) {
      throw const FormatException('备份文件必须是 JSON 对象');
    }
    final map = decoded.map((key, value) => MapEntry(key.toString(), value));
    if (map['format'] != BackupSnapshot.formatId) {
      throw const FormatException('不是 Vocab Sprint 备份文件');
    }
    final version = map['version'];
    if (version is! int || version < 1 || version > BackupSnapshot.version) {
      throw FormatException('不支持的备份版本：$version');
    }

    final banksRaw = map['banks'];
    final wordsRaw = map['words'];
    final statesRaw = map['states'];
    if (banksRaw is! List || wordsRaw is! List || statesRaw is! List) {
      throw const FormatException('备份缺少 banks / words / states 列表');
    }

    final banks = <WordBank>[];
    for (var i = 0; i < banksRaw.length; i++) {
      final row = banksRaw[i];
      if (row is! Map) {
        throw FormatException('banks[$i] 必须是对象');
      }
      final item = row.map((key, value) => MapEntry(key.toString(), value));
      final id = item['id']?.toString() ?? '';
      final name = item['name']?.toString() ?? '';
      if (id.isEmpty || name.isEmpty) {
        throw FormatException('banks[$i] 缺少 id 或 name');
      }
      banks.add(
        WordBank(
          id: id,
          name: name,
          source: item['source']?.toString() ?? 'backup',
          createdAt: DateTime.tryParse(item['createdAt']?.toString() ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0),
        ),
      );
    }

    final words = <VocabWord>[];
    for (var i = 0; i < wordsRaw.length; i++) {
      final row = wordsRaw[i];
      if (row is! Map) {
        throw FormatException('words[$i] 必须是对象');
      }
      final item = row.map((key, value) => MapEntry(key.toString(), value));
      try {
        words.add(VocabWord.fromMap(item.cast<String, Object?>()));
      } catch (_) {
        throw FormatException('words[$i] 字段不完整');
      }
    }

    final states = <WordState>[];
    for (var i = 0; i < statesRaw.length; i++) {
      final row = statesRaw[i];
      if (row is! Map) {
        throw FormatException('states[$i] 必须是对象');
      }
      final item = row.map((key, value) => MapEntry(key.toString(), value));
      try {
        states.add(WordState.fromMap(item.cast<String, Object?>()));
      } catch (_) {
        throw FormatException('states[$i] 字段不完整');
      }
    }

    final checkinsRaw = map['reviewCheckins'];
    final checkins = <String>[
      if (checkinsRaw is List)
        for (final day in checkinsRaw) day.toString(),
    ];

    final rate = (map['speechRate'] as num?)?.toDouble() ?? 1.0;
    return BackupSnapshot(
      exportedAt: DateTime.tryParse(map['exportedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      activeBankId: map['activeBankId']?.toString(),
      studyMode: StudyMode.values.firstWhere(
        (mode) => mode.name == map['studyMode'],
        orElse: () => StudyMode.selfStudy,
      ),
      studyDuration: Duration(
        milliseconds: (map['studyDurationMs'] as num?)?.toInt() ?? 0,
      ),
      speechSettings: SpeechSettings(
        rate: rate.clamp(0.6, 1.2),
        autoPlayOnReveal: map['autoPlayOnReveal'] == true,
      ),
      reviewCheckins: checkins,
      banks: banks,
      words: words,
      states: states,
    );
  }

  String _stripBom(String content) {
    if (content.startsWith('\uFEFF')) {
      return content.substring(1);
    }
    return content;
  }
}
