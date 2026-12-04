import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gnps_learning_hub/providers/progress_providers.dart';
import 'package:gnps_learning_hub/config/router.dart';
import 'package:gnps_learning_hub/config/ui_config.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'widgets/common/web_portrait_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Enable edge-to-edge support on Android
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    systemNavigationBarColor: Colors.transparent,
    statusBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    statusBarIconBrightness: Brightness.dark,
  ));

  await Hive.initFlutter();

  runApp(const ProviderScope(child: LearningHubApp()));
}

class LearningHubApp extends ConsumerWidget {
  const LearningHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(progressProvider);
    final seedColor = progressAsync.maybeWhen(
      data: (progress) => Color(progress.themeSeedColor),
      orElse: () => AppColors.defaultSeed,
    );
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Gurmukhi Sikho',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
        useMaterial3: true,
      ),
      routerConfig: router,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        if (!kIsWeb) return child;
        return WebPortraitWrapper(child: child);
      },
    );
  }
}
