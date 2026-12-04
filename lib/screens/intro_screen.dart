import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../config/app_routes.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: AppInsets.screen,
          child: Column(
            children: [
              const Spacer(),
              Text(
                UIStrings.appNameGurmukhi,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.ms),
              Text(
                UIStrings.introTagline,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    context.push(AppRoutes.goalSetup);
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Text(UIStrings.getStarted),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
