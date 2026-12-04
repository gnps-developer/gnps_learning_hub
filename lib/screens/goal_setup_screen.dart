import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/app_routes.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';
import '../providers/progress_providers.dart';

class GoalSetupScreen extends ConsumerStatefulWidget {
  const GoalSetupScreen({super.key});

  @override
  ConsumerState<GoalSetupScreen> createState() => _GoalSetupScreenState();
}

class _GoalSetupScreenState extends ConsumerState<GoalSetupScreen> {
  int _selectedMinutes = 10;

  static final _options = [
    (
      minutes: 5,
      label: UIStrings.goalCasual,
      sub: UIStrings.goalMinutesPerDay(5),
    ),
    (
      minutes: 10,
      label: UIStrings.goalRegular,
      sub: UIStrings.goalMinutesPerDay(10),
    ),
    (
      minutes: 15,
      label: UIStrings.goalSerious,
      sub: UIStrings.goalMinutesPerDay(15),
    ),
    (
      minutes: 20,
      label: UIStrings.goalIntense,
      sub: UIStrings.goalMinutesPerDay(20),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(UIStrings.goalTitle)),
      body: SafeArea(
        child: Padding(
          padding: AppInsets.screen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                UIStrings.goalQuestion,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              ..._options.map((opt) {
                final selected = _selectedMinutes == opt.minutes;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.ms),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () => setState(() => _selectedMinutes = opt.minutes),
                    child: Container(
                      padding: AppInsets.card,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: selected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          width: selected ? 2 : 1,
                        ),
                        color: selected
                            ? Theme.of(context).colorScheme.primaryContainer
                                  .withValues(alpha: AppOpacity.muted)
                            : null,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt.label,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                                Text(opt.sub),
                              ],
                            ),
                          ),
                          if (selected)
                            Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const Spacer(),
              FilledButton(
                onPressed: () async {
                  await ref
                      .read(progressProvider.notifier)
                      .updateDailyGoal(_selectedMinutes);
                  if (context.mounted) {
                    context.push(AppRoutes.avatarSelection);
                  }
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Text(UIStrings.continueLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
