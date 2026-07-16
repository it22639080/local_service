import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/provider_dashboard_remote_datasource.dart';
import '../../data/models/provider_dashboard_model.dart';
import '../../data/models/provider_earnings_summary_model.dart';
import '../../data/repositories/provider_dashboard_repository_impl.dart';
import '../../domain/repositories/provider_dashboard_repository.dart';

final providerDashboardRepositoryProvider =
    Provider<ProviderDashboardRepository>((ref) {
  return ProviderDashboardRepositoryImpl(
    ProviderDashboardRemoteDatasource(ref.watch(dioClientProvider)),
  );
});

final providerDashboardProvider =
    FutureProvider<ProviderDashboardModel>((ref) async {
  final repository = ref.watch(providerDashboardRepositoryProvider);
  final profile = await repository.fetchDashboardProfile();
  final requests = await repository.fetchRequests();
  final jobs = await repository.fetchJobs();
  final allJobs = jobs.items;
  final completedJobs =
      allJobs.where((booking) => booking.status == 'completed').toList();

  return ProviderDashboardModel(
    profile: profile,
    pendingRequests: requests.items.length,
    acceptedJobs:
        allJobs.where((booking) => booking.status == 'accepted').length,
    inProgressJobs:
        allJobs.where((booking) => booking.status == 'in_progress').length,
    completedJobs: completedJobs.length,
    estimatedEarnings: completedJobs.fold<double>(
      0,
      (total, booking) =>
          total + (booking.finalPrice ?? booking.estimatedPrice ?? 0),
    ),
    recentRequests: requests.items.take(3).toList(),
  );
});

final providerEarningsProvider =
    FutureProvider<ProviderEarningsSummaryModel>((ref) {
  return ref.watch(providerDashboardRepositoryProvider).fetchEarningsSummary();
});
