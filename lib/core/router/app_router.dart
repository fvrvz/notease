import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:notease/features/notes/presentation/pages/notes_home_page.dart';
import 'package:notease/features/auth/presentation/pages/welcome_page.dart';
import 'package:notease/features/settings/presentation/pages/settings_page.dart';
import 'package:notease/features/notes/presentation/pages/note_editor_page.dart';

/// Tracks whether a route transition is currently in progress.
final isNavigatingProvider = Provider<ValueNotifier<bool>>((ref) {
  final notifier = ValueNotifier<bool>(false);
  ref.onDispose(notifier.dispose);
  return notifier;
});

/// Navigator observer that toggles [isNavigating] during route transitions.
class NavigationProgressObserver extends NavigatorObserver {
  NavigationProgressObserver(
    this.isNavigating, {
    this.displayDuration = const Duration(milliseconds: 250),
  });

  final ValueNotifier<bool> isNavigating;
  final Duration displayDuration;
  Timer? _timer;

  void _trigger() {
    _timer?.cancel();
    void start() {
      isNavigating.value = true;
      _timer = Timer(displayDuration, () {
        isNavigating.value = false;
      });
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => start());
    } else {
      start();
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) {
      _trigger();
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) {
      _trigger();
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null && oldRoute != null) {
      _trigger();
    }
  }

  void dispose() {
    _timer?.cancel();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final isNavigating = ref.watch(isNavigatingProvider);
  final observer = NavigationProgressObserver(isNavigating);
  ref.onDispose(observer.dispose);

  return GoRouter(
    initialLocation: '/',
    observers: [observer],
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const NotesHomePage(),
      ),
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/note/:id',
        name: 'note-editor',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return NoteEditorPage(noteId: id);
        },
      ),
    ],
  );
});
