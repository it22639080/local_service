import { axiosClient, unwrap } from "@/src/api/axiosClient";
import { endpoints } from "@/src/api/endpoints";

export type DashboardData = {
  stats: Record<string, number>;
  charts: {
    bookingStatus: Array<{ name: string; value: number }>;
    revenue: Array<{ name: string; total: number }>;
    userGrowth: Array<{ name: string; total: number }>;
    providerApproval: Array<{ name: string; value: number }>;
  };
  recentBookings: Array<Record<string, unknown>>;
  pendingProviders: Array<Record<string, unknown>>;
  recentComplaints: Array<Record<string, unknown>>;
  recentPayments: Array<Record<string, unknown>>;
};

export async function fetchDashboard() {
  const response = await axiosClient.get(endpoints.dashboard);
  return unwrap<DashboardData>(response);
}
