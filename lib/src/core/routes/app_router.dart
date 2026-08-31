import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_provider.dart';
import '../../features/auth/presentation/screens/change_password_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/verify_otp_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/garden/presentation/screens/care_schedule_screen.dart';
import '../../features/garden/presentation/screens/garden_calendar_screen.dart';
import '../../features/garden/presentation/screens/garden_list_screen.dart';
import '../../features/garden/presentation/screens/user_plant_detail_screen.dart';
import '../../features/marketplace/presentation/screens/contact_seller_screen.dart';
import '../../features/marketplace/presentation/screens/conversation_screen.dart';
import '../../features/marketplace/presentation/screens/create_listing_screen.dart';
import '../../features/marketplace/presentation/screens/edit_listing_screen.dart';
import '../../features/marketplace/presentation/screens/inbox_screen.dart';
import '../../features/marketplace/presentation/screens/listing_detail_screen.dart';
import '../../features/marketplace/presentation/screens/marketplace_home_screen.dart';
import '../../features/plants/presentation/screens/identify_plant_screen.dart';
import '../../features/plants/presentation/screens/identify_result_screen.dart';
import '../../features/plants/presentation/screens/plant_profile_screen.dart';
import 'app_route_constants.dart';
import '../widgets/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        name: RouteNames.splash,
        path: RoutePaths.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: RouteNames.login,
        path: RoutePaths.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        name: RouteNames.register,
        path: RoutePaths.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        name: RouteNames.forgotPassword,
        path: RoutePaths.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        name: RouteNames.verifyOtp,
        path: RoutePaths.verifyOtp,
        builder: (context, state) => const VerifyOtpScreen(),
      ),
      GoRoute(
        name: RouteNames.resetPassword,
        path: RoutePaths.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            name: RouteNames.dashboard,
            path: RoutePaths.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            name: RouteNames.changePassword,
            path: RoutePaths.changePassword,
            builder: (context, state) => const ChangePasswordScreen(),
          ),
          GoRoute(
            name: RouteNames.garden,
            path: RoutePaths.garden,
            builder: (context, state) => const GardenListScreen(),
          ),
          GoRoute(
            name: RouteNames.gardenCalendar,
            path: RoutePaths.gardenCalendar,
            builder: (context, state) => const GardenCalendarScreen(),
          ),
          GoRoute(
            name: RouteNames.careSchedule,
            path: RoutePaths.careSchedule,
            builder: (context, state) => const CareScheduleScreen(),
          ),
          GoRoute(
            name: RouteNames.userPlantDetail,
            path: RoutePaths.userPlantDetail,
            builder: (context, state) {
              final plantId = state.pathParameters['plantId']!;
              return UserPlantDetailScreen(plantId: plantId);
            },
          ),
          GoRoute(
            name: RouteNames.identifyPlant,
            path: RoutePaths.identifyPlant,
            builder: (context, state) => const IdentifyPlantScreen(),
          ),
          GoRoute(
            name: RouteNames.identifyResult,
            path: RoutePaths.identifyResult,
            builder: (context, state) {
              final resultId = state.pathParameters['resultId']!;
              return IdentifyResultScreen(resultId: resultId);
            },
          ),
          GoRoute(
            name: RouteNames.plantProfile,
            path: RoutePaths.plantProfile,
            builder: (context, state) {
              final plantId = state.pathParameters['plantId']!;
              return PlantProfileScreen(plantId: plantId);
            },
          ),
          GoRoute(
            name: RouteNames.marketplaceHome,
            path: RoutePaths.marketplaceHome,
            builder: (context, state) => const MarketplaceHomeScreen(),
          ),
          GoRoute(
            name: RouteNames.listingDetail,
            path: RoutePaths.listingDetail,
            builder: (context, state) {
              final listingId = state.pathParameters['listingId']!;
              return ListingDetailScreen(listingId: listingId);
            },
          ),
          GoRoute(
            name: RouteNames.createListing,
            path: RoutePaths.createListing,
            builder: (context, state) {
              final uri = Uri.parse(state.location);
              final title = uri.queryParameters['title'];
              final category = uri.queryParameters['category'];
              final description = uri.queryParameters['description'];
              final imageUrl = uri.queryParameters['imageUrl'];
              final plantId = uri.queryParameters['plantId'];
              return CreateListingScreen(
                initialTitle: title,
                initialCategory: category,
                initialDescription: description,
                initialImageUrl: imageUrl?.isNotEmpty == true ? imageUrl : null,
                plantId: plantId?.isNotEmpty == true ? plantId : null,
              );
            },
          ),
          GoRoute(
            name: RouteNames.editListing,
            path: RoutePaths.editListing,
            builder: (context, state) {
              final listingId = state.pathParameters['listingId']!;
              return EditListingScreen(listingId: listingId);
            },
          ),
          GoRoute(
            name: RouteNames.inbox,
            path: RoutePaths.inbox,
            builder: (context, state) => const InboxScreen(),
          ),
          GoRoute(
            name: RouteNames.conversation,
            path: RoutePaths.conversation,
            builder: (context, state) {
              final conversationId = state.pathParameters['conversationId']!;
              return ConversationScreen(conversationId: conversationId);
            },
          ),
          GoRoute(
            name: RouteNames.contactSeller,
            path: RoutePaths.contactSeller,
            builder: (context, state) {
              final listingId = state.pathParameters['listingId']!;
              return ContactSellerScreen(listingId: listingId);
            },
          ),
        ],
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final location = state.location;
      final isLoggedIn = authState.maybeWhen(
        data: (user) => user != null,
        orElse: () => false,
      );

      // Always allow splash to render while auth loads
      if (location == RoutePaths.splash) {
        return null;
      }

      final authFreePaths = <String>[
        RoutePaths.login,
        RoutePaths.register,
        RoutePaths.forgotPassword,
        RoutePaths.verifyOtp,
        RoutePaths.resetPassword,
      ];
      final isAuthPath = authFreePaths.contains(location);

      if (!isLoggedIn && !isAuthPath) {
        return RoutePaths.splash;
      }
      if (isLoggedIn && isAuthPath) {
        return RoutePaths.dashboard;
      }
      return null;
    },
    errorBuilder: (context, state) =>
        const Scaffold(body: Center(child: Text('Page not found'))),
  );
});
