import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notease/core/theme/app_theme.dart';
import 'package:notease/core/theme/theme_provider.dart';
import 'package:notease/core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: NoteEaseApp(),
    ),
  );
}

class NoteEaseApp extends ConsumerWidget {
  const NoteEaseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isNavigating = ref.watch(isNavigatingProvider);

    return MaterialApp.router(
      title: 'NoteEase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        return Stack(
          children: [
            if (child != null) child,
            ValueListenableBuilder<bool>(
              valueListenable: isNavigating,
              builder: (context, navigating, _) {
                if (!navigating) return const SizedBox.shrink();
                return const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: SafeArea(
                      bottom: false,
                      child: LinearProgressIndicator(minHeight: 3),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
