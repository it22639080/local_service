import '../../../provider_application/data/models/provider_profile_model.dart';
import 'provider_booking_model.dart';

class ProviderDashboardModel {
  const ProviderDashboardModel({
    required this.profile,
    required this.pendingRequests,
    required this.acceptedJobs,
    required this.inProgressJobs,
    required this.completedJobs,
    required this.estimatedEarnings,
    required this.recentRequests,
  });

  final ProviderProfileModel profile;
  final int pendingRequests;
  final int acceptedJobs;
  final int inProgressJobs;
  final int completedJobs;
  final double estimatedEarnings;
  final List<ProviderBookingModel> recentRequests;
}
