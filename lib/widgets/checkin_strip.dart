import 'package:material_ui/material_ui.dart';

import '../data/vocab_store.dart';
import '../theme/app_theme.dart';

class CheckinStrip extends StatelessWidget {
  const CheckinStrip({
    super.key,
    required this.today,
    required this.checkinDays,
    required this.streak,
  });

  final DateTime today;
  final Set<String> checkinDays;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final days = [
      for (var i = 6; i >= 0; i--)
        DateTime(today.year, today.month, today.day).subtract(Duration(days: i)),
    ];
    const labels = ['一', '二', '三', '四', '五', '六', '日'];

    return Container(
      key: const Key('checkin-strip'),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '近 7 天复习打卡',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Text(
                '连续 $streak 天',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.tealDeep,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: _DayDot(
                    label: labels[day.weekday - 1],
                    checked: checkinDays.contains(dayKey(day)),
                    isToday: dayKey(day) == dayKey(today),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.label,
    required this.checked,
    required this.isToday,
  });

  final String label;
  final bool checked;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: checked ? AppColors.teal : AppColors.cream,
            shape: BoxShape.circle,
            border: Border.all(
              color: isToday ? AppColors.amber : AppColors.line,
              width: isToday ? 2 : 1,
            ),
          ),
          child: Icon(
            checked ? Icons.check : Icons.circle_outlined,
            size: 16,
            color: checked ? Colors.white : AppColors.slate,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isToday ? AppColors.ink : AppColors.slate,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
