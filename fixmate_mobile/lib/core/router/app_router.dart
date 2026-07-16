import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/session_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/bookings/presentation/screens/booking_confirmation_screen.dart';
import '../../features/bookings/presentation/screens/booking_details_screen.dart';
import '../../features/bookings/presentation/screens/booking_form_screen.dart';
import '../../features/bookings/presentation/screens/my_bookings_screen.dart';
import '../../features/categories/presentation/screens/categories_screen.dart';
import '../../features/chat/presentation/screens/chat_list_screen.dart';
import '../../features/chat/presentation/screens/chat_room_screen.dart';
import '../../features/home/presentation/screens/customer_home_screen.dart';
import '../../features/monetization/presentation/screens/provider_boost_screen.dart';
import '../../features/monetization/presentation/screens/provider_subscription_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/payments/presentation/screens/payment_confirmation_screen.dart';
import '../../features/payments/presentation/screens/payment_details_screen.dart';
import '../../features/payments/presentation/screens/payment_history_screen.dart';
import '../../features/payments/presentation/screens/payment_method_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/provider_application/presentation/screens/provider_application_screen.dart';
import '../../features/provider_application/presentation/screens/provider_application_status_screen.dart';
import '../../features/providers/presentation/screens/nearby_providers_screen.dart';
import '../../features/providers/presentation/screens/provider_details_screen.dart';
import '../../features/provider_dashboard/presentation/screens/provider_booking_requests_screen.dart';
import '../../features/provider_dashboard/presentation/screens/provider_dashboard_screen.dart';
import '../../features/provider_dashboard/presentation/screens/provider_earnings_screen.dart';
import '../../features/provider_dashboard/presentation/screens/provider_job_details_screen.dart';
import '../../features/provider_dashboard/presentation/screens/provider_jobs_screen.dart';
import '../../features/provider_dashboard/presentation/screens/provider_service_profile_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const roleSelection = '/role-selection';
  static const login = '/login';
  static const register = '/register';
  static const customerHome = '/customer-home';
  static const providerDashboard = '/provider-dashboard';
  static const providerApplication = '/provider-application';
  static const providerApplicationStatus = '/provider-application-status';
  static const providerBookingRequests = '/provider-booking-requests';
  static const providerJobs = '/provider-jobs';
  static const providerEarnings = '/provider-earnings';
  static const providerServiceProfile = '/provider-service-profile';
  static const profile = '/profile';
  static const categories = '/categories';
  static const nearbyProviders = '/nearby-providers';
  static const bookingConfirmation = '/booking-confirmation';
  static const myBookings = '/my-bookings';
  static const chats = '/chats';
  static const notifications = '/notifications';
  static const paymentHistory = '/payment-history';
  static const providerBoost = '/provider-boost';
  static const providerSubscription = '/provider-subscription';

  static String providerDetails(String id) => '/provider-details/$id';

  static String bookingForm(String providerId, {String? categoryId}) {
    final query = categoryId == null ? '' : '?categoryId=$categoryId';
    return '/booking-form/$providerId$query';
  }

  static String bookingDetails(String id) => '/booking-details/$id';

  static String paymentMethod(String bookingId) => '/payment-method/$bookingId';

  static String paymentConfirmation(String paymentId) =>
      '/payment-confirmation/$paymentId';

  static String paymentDetails(String paymentId) =>
      '/payment-details/$paymentId';

  static String providerJobDetails(String id) => '/provider-job-details/$id';

  static String chatRoom(String chatId) => '/chat-room/$chatId';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: SessionState.isExpired,
    redirect: (context, state) {
      final publicRoutes = {
        AppRoutes.splash,
        AppRoutes.onboarding,
        AppRoutes.roleSelection,
        AppRoutes.login,
        AppRoutes.register,
      };
      if (SessionState.isExpired.value &&
          !publicRoutes.contains(state.uri.path)) {
        return AppRoutes.login;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _fadePage(
          state,
          const SplashScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => _slidePage(
          state,
          const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.roleSelection,
        pageBuilder: (context, state) => _slidePage(
          state,
          const RoleSelectionScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _slidePage(state, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) =>
            _slidePage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: AppRoutes.customerHome,
        pageBuilder: (context, state) =>
            _slidePage(state, const CustomerHomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.categories,
        pageBuilder: (context, state) =>
            _slidePage(state, const CategoriesScreen()),
      ),
      GoRoute(
        path: AppRoutes.nearbyProviders,
        pageBuilder: (context, state) => _slidePage(
          state,
          NearbyProvidersScreen(
            categoryId: state.uri.queryParameters['categoryId'],
          ),
        ),
      ),
      GoRoute(
        path: '/provider-details/:id',
        pageBuilder: (context, state) => _slidePage(
          state,
          ProviderDetailsScreen(providerId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/booking-form/:providerId',
        pageBuilder: (context, state) => _slidePage(
          state,
          BookingFormScreen(
            providerId: state.pathParameters['providerId'] ?? '',
            categoryId: state.uri.queryParameters['categoryId'],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingConfirmation,
        pageBuilder: (context, state) => _slidePage(
          state,
          const BookingConfirmationScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.myBookings,
        pageBuilder: (context, state) =>
            _slidePage(state, const MyBookingsScreen()),
      ),
      GoRoute(
        path: AppRoutes.chats,
        pageBuilder: (context, state) =>
            _slidePage(state, const ChatListScreen()),
      ),
      GoRoute(
        path: '/chat-room/:chatId',
        pageBuilder: (context, state) => _slidePage(
          state,
          ChatRoomScreen(chatId: state.pathParameters['chatId'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (context, state) =>
            _slidePage(state, const NotificationsScreen()),
      ),
      GoRoute(
        path: '/booking-details/:id',
        pageBuilder: (context, state) => _slidePage(
          state,
          BookingDetailsScreen(bookingId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/payment-method/:bookingId',
        pageBuilder: (context, state) => _slidePage(
          state,
          PaymentMethodScreen(
            bookingId: state.pathParameters['bookingId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: '/payment-confirmation/:paymentId',
        pageBuilder: (context, state) => _slidePage(
          state,
          PaymentConfirmationScreen(
            paymentId: state.pathParameters['paymentId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.paymentHistory,
        pageBuilder: (context, state) =>
            _slidePage(state, const PaymentHistoryScreen()),
      ),
      GoRoute(
        path: '/payment-details/:paymentId',
        pageBuilder: (context, state) => _slidePage(
          state,
          PaymentDetailsScreen(
            paymentId: state.pathParameters['paymentId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.providerDashboard,
        pageBuilder: (context, state) =>
            _slidePage(state, const ProviderDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.providerApplication,
        pageBuilder: (context, state) =>
            _slidePage(state, const ProviderApplicationScreen()),
      ),
      GoRoute(
        path: AppRoutes.providerApplicationStatus,
        pageBuilder: (context, state) =>
            _slidePage(state, const ProviderApplicationStatusScreen()),
      ),
      GoRoute(
        path: AppRoutes.providerBookingRequests,
        pageBuilder: (context, state) =>
            _slidePage(state, const ProviderBookingRequestsScreen()),
      ),
      GoRoute(
        path: AppRoutes.providerJobs,
        pageBuilder: (context, state) =>
            _slidePage(state, const ProviderJobsScreen()),
      ),
      GoRoute(
        path: '/provider-job-details/:id',
        pageBuilder: (context, state) => _slidePage(
          state,
          ProviderJobDetailsScreen(bookingId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.providerEarnings,
        pageBuilder: (context, state) =>
            _slidePage(state, const ProviderEarningsScreen()),
      ),
      GoRoute(
        path: AppRoutes.providerServiceProfile,
        pageBuilder: (context, state) =>
            _slidePage(state, const ProviderServiceProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.providerBoost,
        pageBuilder: (context, state) =>
            _slidePage(state, const ProviderBoostScreen()),
      ),
      GoRoute(
        path: AppRoutes.providerSubscription,
        pageBuilder: (context, state) =>
            _slidePage(state, const ProviderSubscriptionScreen()),
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder: (context, state) =>
            _slidePage(state, const ProfileScreen()),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri.path}'),
      ),
    ),
  );
});

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final tween = Tween<Offset>(
        begin: const Offset(0.04, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic));

      return FadeTransition(
        opacity: animation,
        child: SlideTransition(position: animation.drive(tween), child: child),
      );
    },
  );
}
