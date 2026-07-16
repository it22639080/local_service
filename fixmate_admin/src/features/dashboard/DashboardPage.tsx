"use client";

import { useEffect, useState } from "react";
import {
  BadgeDollarSign,
  BriefcaseBusiness,
  CheckCircle2,
  ClipboardList,
  UserCheck,
  Users,
} from "lucide-react";
import { BookingStatusChart } from "@/src/components/charts/BookingStatusChart";
import { RevenueChart } from "@/src/components/charts/RevenueChart";
import { UserGrowthChart } from "@/src/components/charts/UserGrowthChart";
import { EmptyState } from "@/src/components/common/EmptyState";
import { ErrorState } from "@/src/components/common/ErrorState";
import { LoadingSpinner } from "@/src/components/common/LoadingSpinner";
import { PageHeader } from "@/src/components/common/PageHeader";
import { StatCard } from "@/src/components/common/StatCard";
import { StatusBadge } from "@/src/components/common/StatusBadge";
import { formatCurrency } from "@/src/utils/formatCurrency";
import { DashboardData, fetchDashboard } from "./dashboardService";

export function DashboardPage() {
  const [data, setData] = useState<DashboardData | null>(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchDashboard()
      .then(setData)
      .catch((err: unknown) =>
        setError(err instanceof Error ? err.message : "Dashboard failed"),
      )
      .finally(() => setLoading(false));
  }, []);

  if (loading) return <LoadingSpinner label="Loading dashboard..." />;
  if (error) return <ErrorState message={error} />;
  if (!data) return <EmptyState />;

  const stats = data.stats;
  return (
    <>
      <PageHeader
        title="Dashboard"
        description="Platform health, marketplace activity, revenue, and review queues."
      />
      <section className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Total users" value={stats.totalUsers ?? 0} icon={Users} />
        <StatCard label="Total providers" value={stats.totalProviders ?? 0} icon={UserCheck} />
        <StatCard label="Pending approvals" value={stats.pendingProviders ?? 0} icon={ClipboardList} />
        <StatCard label="Total revenue" value={formatCurrency(stats.totalRevenue)} icon={BadgeDollarSign} />
        <StatCard label="Total bookings" value={stats.totalBookings ?? 0} icon={BriefcaseBusiness} />
        <StatCard label="Completed bookings" value={stats.completedBookings ?? 0} icon={CheckCircle2} />
        <StatCard label="Customers" value={stats.totalCustomers ?? 0} icon={Users} />
        <StatCard label="Open complaints" value={stats.openComplaints ?? 0} icon={ClipboardList} />
      </section>
      <section className="mt-6 grid gap-6 xl:grid-cols-3">
        <RevenueChart data={data.charts.revenue} />
        <BookingStatusChart data={data.charts.bookingStatus} />
        <UserGrowthChart data={data.charts.userGrowth} />
      </section>
      <section className="mt-6 grid gap-6 xl:grid-cols-2">
        <Activity title="Recent bookings" rows={data.recentBookings} labelKey="title" statusKey="status" />
        <Activity title="Pending providers" rows={data.pendingProviders} labelKey="businessName" statusKey="approvalStatus" />
        <Activity title="Recent complaints" rows={data.recentComplaints} labelKey="reason" statusKey="status" />
        <Activity title="Recent payments" rows={data.recentPayments} labelKey="transactionId" statusKey="paymentStatus" />
      </section>
    </>
  );
}

function Activity({
  title,
  rows,
  labelKey,
  statusKey,
}: {
  title: string;
  rows: Array<Record<string, unknown>>;
  labelKey: string;
  statusKey: string;
}) {
  return (
    <section className="rounded-2xl border border-border bg-white p-5 shadow-sm">
      <h2 className="font-black">{title}</h2>
      <div className="mt-4 space-y-3">
        {rows.length ? (
          rows.map((row, index) => (
            <div className="flex items-center justify-between gap-4 rounded-2xl bg-slate-50 p-4" key={`${title}-${index}`}>
              <p className="min-w-0 truncate text-sm font-bold">
                {String(row[labelKey] ?? row.id ?? "Record")}
              </p>
              <StatusBadge value={String(row[statusKey] ?? "new")} />
            </div>
          ))
        ) : (
          <p className="text-sm text-muted">No recent records.</p>
        )}
      </div>
    </section>
  );
}
