// lib/src/routing/app_router.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/auth_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/presentation/create_profile_screen.dart';
import 'package:wounded_heroes_app/src/features/authentication/presentation/forgot_password_screen.dart';
import 'package:wounded_heroes_app/src/features/authentication/presentation/sign_in_screen.dart';
import 'package:wounded_heroes_app/src/features/authentication/presentation/sign_up_screen.dart';
import 'package:wounded_heroes_app/src/features/bookings/presentation/program_detail_screen.dart';
import 'package:wounded_heroes_app/src/features/bookings/presentation/program_list_screen.dart';
import 'package:wounded_heroes_app/src/features/bookings/domain/program_model.dart';
import 'package:wounded_heroes_app/src/features/home/presentation/home_screen.dart';
import 'package:wounded_heroes_app/src/features/home/presentation/splash_screen.dart';
import 'package:wounded_heroes_app/src/features/progression_tracking/presentation/progression_tracking_screen.dart';
import 'package:wounded_heroes_app/src/features/authentication/presentation/profile_screen.dart';
import 'package:wounded_heroes_app/src/features/bookings/presentation/program_admin_screen.dart';
import 'package:wounded_heroes_app/src/features/bookings/presentation/program_creation_screen.dart';
import 'package:wounded_heroes_app/src/features/authentication/presentation/user_management_screen.dart';
import 'package:wounded_heroes_app/src/features/bookings/presentation/program_management_screen.dart';
import 'package:wounded_heroes_app/src/features/progression_tracking/presentation/progress_review_screen.dart';
import 'package:bottom_navy_bar/bottom_navy_bar.dart';

CustomTransitionPage<T> buildPageWithTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.ease;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(
        position: animation.drive(tween),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}

class _ScaffoldWithNavBar extends StatelessWidget {
  const _ScaffoldWithNavBar({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final AuthRepository authRepo = AuthRepository();
    final Color primaryColor = Theme.of(context).primaryColor;

    final bool isAdminRole = authRepo.currentUser != null;

    final List<BottomNavyBarItem> navBarItems = [
      BottomNavyBarItem(
        icon: const Icon(Icons.event_note_outlined),
        title: const Text('Programs'),
        textAlign: TextAlign.center,
        activeColor: primaryColor,
        inactiveColor: Colors.grey.shade600,
      ),
      BottomNavyBarItem(
        icon: const Icon(Icons.settings_outlined),
        title: const Text('Settings'),
        textAlign: TextAlign.center,
        activeColor: primaryColor,
        inactiveColor: Colors.grey.shade600,
      ),
      BottomNavyBarItem(
        icon: const Icon(Icons.home_outlined),
        title: const Text('Home'),
        textAlign: TextAlign.center,
        activeColor: primaryColor,
        inactiveColor: Colors.grey.shade600,
      ),
    ];

    if (isAdminRole) {
      navBarItems.add(
        BottomNavyBarItem(
          icon: const Icon(Icons.security_outlined),
          title: const Text('Admin'),
          textAlign: TextAlign.center,
          activeColor: primaryColor,
          inactiveColor: Colors.grey.shade600,
        ),
      );
    }

    final List<BottomNavyBarItem> finalNavItems = [
      ...navBarItems,
      BottomNavyBarItem(
        icon: const Icon(Icons.logout_outlined),
        title: const Text('Logout'),
        textAlign: TextAlign.center,
        activeColor: Colors.red,
        inactiveColor: Colors.grey.shade600,
      ),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavyBar(
        selectedIndex: navigationShell.currentIndex,
        showElevation: true,
        containerHeight: 60,
        onItemSelected: (index) async {
          final int logoutIndex = finalNavItems.length - 1;

          if (index == logoutIndex) {
            authRepo.signOut();
            return;
          }

          if (index >= 0 && index < 4) {
            navigationShell.goBranch(index);
          }
        },
        items: finalNavItems,
      ),
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRoute {
  static const String home = '/';
  static const String splash = '/splash';
  static const String signIn = '/signIn';
  static const String signUp = '/signUp';
  static const String forgotPassword = '/forgotPassword';
  static const String createProfile = '/createProfile';

  static const String programs = '/programs';
  static const String programDetail = 'detail';
  static const String programProgress = 'progress';

  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String progressSummary = '/progress-summary';

  static const String admin = '/admin';
  static const String adminCreateProgram = 'create-program';
  static const String adminManageUsers = 'manage-users';
  static const String adminManagePrograms = '/manage-programs';
  static const String adminEditProgram = 'edit-program';
  static const String adminReviewProgress = 'review-progress';
}

final router = GoRouter(
  initialLocation: AppRoute.splash,
  refreshListenable: GoRouterRefreshStream(AuthRepository().authStateChanges),
  routes: [
    GoRoute(
      path: AppRoute.splash,
      name: AppRoute.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '${AppRoute.programs}/:id',
      name: AppRoute.programDetail,
      builder: (context, state) {
        final programId = state.pathParameters['id']!;
        return ProgramDetailScreen(programId: programId);
      },
      routes: [
        GoRoute(
          path: AppRoute.programProgress,
          name: AppRoute.programProgress,
          builder: (context, state) {
            final program = state.extra as Program;
            final userId = AuthRepository().currentUser!.uid;
            return ProgressionTrackingScreen(
              programId: program.id,
              userId: userId,
              programTitle: program.title,
            );
          },
        ),
      ],
    ),

    GoRoute(
      path: AppRoute.signIn,
      name: AppRoute.signIn,
      pageBuilder: (context, state) => buildPageWithTransition(
        context: context,
        state: state,
        child: const SignInScreen(),
      ),
    ),
    GoRoute(
      path: AppRoute.signUp,
      name: AppRoute.signUp,
      pageBuilder: (context, state) => buildPageWithTransition(
        context: context,
        state: state,
        child: const SignUpScreen(),
      ),
    ),
    GoRoute(
      path: AppRoute.forgotPassword,
      name: AppRoute.forgotPassword,
      pageBuilder: (context, state) => buildPageWithTransition(
        context: context,
        state: state,
        child: const ForgotPasswordScreen(),
      ),
    ),
    GoRoute(
      path: AppRoute.createProfile,
      name: AppRoute.createProfile,
      pageBuilder: (context, state) => buildPageWithTransition(
        context: context,
        state: state,
        child: const CreateProfileScreen(),
      ),
    ),

    GoRoute(
      path: '${AppRoute.admin}/${AppRoute.adminCreateProgram}',
      name: AppRoute.adminCreateProgram,
      builder: (context, state) => const ProgramCreationScreen(),
    ),
    GoRoute(
      path: '${AppRoute.admin}/${AppRoute.adminManageUsers}',
      name: AppRoute.adminManageUsers,
      builder: (context, state) => const UserManagementScreen(),
    ),
    GoRoute(
      path: '${AppRoute.admin}/${AppRoute.adminReviewProgress}',
      name: AppRoute.adminReviewProgress,
      builder: (context, state) => const ProgressReviewScreen(),
    ),

    GoRoute(
      path: AppRoute.adminManagePrograms,
      name: AppRoute.adminManagePrograms,
      builder: (context, state) => const ProgramManagementScreen(),
    ),

    GoRoute(
      path: '${AppRoute.adminManagePrograms}/:id/${AppRoute.adminEditProgram}',
      name: AppRoute.adminEditProgram,
      builder: (context, state) {
        final program = state.extra as Program;
        return ProgramCreationScreen(program: program);
      },
    ),

    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return _ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoute.programs,
              name: AppRoute.programs,
              builder: (context, state) => const ProgramListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoute.settings,
              name: AppRoute.settings,
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoute.home,
              name: AppRoute.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoute.admin,
              name: AppRoute.admin,
              builder: (context, state) => const ProgramAdminScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
  redirect: (BuildContext context, GoRouterState state) async {
    final authRepo = AuthRepository();
    final bool isLoggedIn = authRepo.currentUser != null;

    final authRoutes = [
      AppRoute.splash,
      AppRoute.signIn,
      AppRoute.signUp,
      AppRoute.forgotPassword,
      AppRoute.createProfile,
    ];

    final isGoingToAuthRoute = authRoutes.contains(state.matchedLocation);

    if (!isLoggedIn) {
      return isGoingToAuthRoute ? null : AppRoute.signIn;
    }

    final bool hasProfile = await authRepo.hasUserProfile();
    final bool isAdminUser = await authRepo.isAdmin();

    if (state.matchedLocation.startsWith(AppRoute.admin) ||
        state.matchedLocation.startsWith(AppRoute.adminManagePrograms)) {
      if (!isAdminUser) {
        return AppRoute.home;
      }
    }

    if (!hasProfile) {
      return AppRoute.createProfile;
    }

    if (isGoingToAuthRoute || state.matchedLocation == AppRoute.createProfile) {
      return AppRoute.home;
    }

    return null;
  },
);
