import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/shell/app_shell.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/tasks/tasks_screen.dart';
import '../../features/focus/focus_screen.dart';
import '../../features/habits/habits_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/notes/notes_screen.dart';
import '../../features/notes/note_editor_screen.dart';
import '../../features/insights/insights_screen.dart';
import '../../features/breathing/breathing_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';

/// LuminaFlow App Router using GoRouter
final appRouter = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    // ─── Onboarding ───────────────────────────────────────────
    GoRoute(
      path: '/onboarding',
      pageBuilder: (context, state) => _buildPage(
        context,
        state,
        const OnboardingScreen(),
      ),
    ),

    // ─── Main Shell with Bottom Navigation ────────────────────
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          pageBuilder: (context, state) => _buildPage(
            context,
            state,
            const DashboardScreen(),
          ),
        ),
        GoRoute(
          path: '/tasks',
          pageBuilder: (context, state) => _buildPage(
            context,
            state,
            const TasksScreen(),
          ),
        ),
        GoRoute(
          path: '/focus',
          pageBuilder: (context, state) => _buildPage(
            context,
            state,
            const FocusScreen(),
          ),
        ),
        GoRoute(
          path: '/habits',
          pageBuilder: (context, state) => _buildPage(
            context,
            state,
            const HabitsScreen(),
          ),
        ),
        GoRoute(
          path: '/calendar',
          pageBuilder: (context, state) => _buildPage(
            context,
            state,
            const CalendarScreen(),
          ),
        ),
        GoRoute(
          path: '/notes',
          pageBuilder: (context, state) => _buildPage(
            context,
            state,
            const NotesScreen(),
          ),
        ),
        GoRoute(
          path: '/insights',
          pageBuilder: (context, state) => _buildPage(
            context,
            state,
            const InsightsScreen(),
          ),
        ),
      ],
    ),

    // ─── Full-Screen Routes ────────────────────────────────────
    GoRoute(
      path: '/note-editor',
      pageBuilder: (context, state) {
        final noteId = state.uri.queryParameters['id'];
        return _buildSlidePage(
          context,
          state,
          NoteEditorScreen(noteId: noteId),
        );
      },
    ),
    GoRoute(
      path: '/breathing',
      pageBuilder: (context, state) => _buildFadePage(
        context,
        state,
        const BreathingScreen(),
      ),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => _buildSlidePage(
        context,
        state,
        const SettingsScreen(),
      ),
    ),
  ],
);

/// Standard smooth fade+scale transition
CustomTransitionPage<void> _buildPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ),
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}

/// Slide-up transition for sheets/editors
CustomTransitionPage<void> _buildSlidePage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).animate(curved),
        child: FadeTransition(opacity: curved, child: child),
      );
    },
    transitionDuration: const Duration(milliseconds: 350),
  );
}

/// Fade transition for immersive screens
CustomTransitionPage<void> _buildFadePage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOutCubic,
        ),
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 450),
  );
}
