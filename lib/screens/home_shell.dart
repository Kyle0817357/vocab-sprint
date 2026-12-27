import 'package:material_ui/material_ui.dart';

import '../services/speech_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'learn_screen.dart';
import 'print_screen.dart';
import 'review_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
    required this.speech,
  });

  final AppController controller;
  final SpeechService speech;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    if (controller.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (controller.error != null) {
      return Scaffold(
        body: Center(child: Text('启动失败：${controller.error}')),
      );
    }

    final pages = [
      DashboardScreen(
        controller: controller,
        speech: widget.speech,
        onOpenTab: (value) => setState(() => index = value),
      ),
      LearnScreen(controller: controller, speech: widget.speech),
      ReviewScreen(controller: controller, speech: widget.speech),
      PrintScreen(controller: controller),
    ];

    const destinations = [
      (Icons.insights_outlined, Icons.insights, '首页'),
      (Icons.menu_book_outlined, Icons.menu_book, '学习'),
      (Icons.replay_outlined, Icons.replay, '复习'),
      (Icons.print_outlined, Icons.print, '打印'),
    ];

    final useRail = AppBreakpoints.useRail(context);
    final body = IndexedStack(index: index, children: pages);

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: (value) => setState(() => index = value),
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.only(top: 12, bottom: 16),
                child: _BrandMark(),
              ),
              destinations: [
                for (final item in destinations)
                  NavigationRailDestination(
                    icon: Icon(item.$1),
                    selectedIcon: Icon(item.$2),
                    label: Text(item.$3),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: [
          for (final item in destinations)
            NavigationDestination(
              icon: Icon(item.$1),
              selectedIcon: Icon(item.$2),
              label: item.$3,
            ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.teal,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.bolt, color: Colors.white),
    );
  }
}
