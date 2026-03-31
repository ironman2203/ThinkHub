import 'package:go_router/go_router.dart';
import '../../features/onboarding/screens/welcome_screen.dart';
import '../../features/onboarding/screens/signup_screen.dart';
import '../../features/onboarding/screens/login_screen.dart';
import '../../features/onboarding/screens/phone_auth_screen.dart';
import '../../features/onboarding/screens/verification_screen.dart';
import '../../features/onboarding/screens/interests_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/groups/screens/groups_screen.dart';
import '../../features/groups/screens/group_workspace_screen.dart';
import '../../features/meetups/screens/meetups_screen.dart';
import '../../features/ai/screens/ai_insights_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../widgets/main_navigation.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/welcome',
    routes: [
      // Onboarding Routes
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/phone-auth',
        builder: (context, state) => const PhoneAuthScreen(),
      ),
      GoRoute(
        path: '/verification',
        builder: (context, state) => const VerificationScreen(),
      ),
      GoRoute(
        path: '/interests',
        builder: (context, state) => const InterestsScreen(),
      ),

      // Main App Routes with Bottom Navigation
      ShellRoute(
        builder: (context, state, child) => MainNavigation(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/groups',
            builder: (context, state) => const GroupsScreen(),
          ),
          GoRoute(
            path: '/meetups',
            builder: (context, state) => const MeetupsScreen(),
          ),
          GoRoute(
            path: '/ai-insights',
            builder: (context, state) => const AIInsightsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      // Group Workspace (Outside bottom nav)
      GoRoute(
        path: '/group/:groupId',
        builder: (context, state) {
          final groupId = state.pathParameters['groupId']!;
          return GroupWorkspaceScreen(groupId: groupId);
        },
      ),
    ],
  );
}
