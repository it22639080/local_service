"use client";

import { useEffect, useState } from "react";
import { useParams } from "next/navigation";
import { PageHeader } from "@/src/components/common/PageHeader";
import { LoadingSpinner } from "@/src/components/common/LoadingSpinner";
import { ErrorState } from "@/src/components/common/ErrorState";
import { StatusBadge } from "@/src/components/common/StatusBadge";
import { formatCurrency } from "@/src/utils/formatCurrency";
import { formatDate } from "@/src/utils/formatDate";
import { fetchBooking } from "./bookingsService";

export function BookingDetailsPage() {
  const params = useParams<{ id: string }>();
  const [booking, setBooking] = useState<Record<string, unknown> | null>(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchBooking(params.id)
      .then(setBooking)
      .catch((err: unknown) => setError(err instanceof Error ? err.message : "Booking failed"))
      .finally(() => setLoading(false));
  }, [params.id]);

  if (loading) return <LoadingSpinner />;
  if (error) return <ErrorState message={error} />;
  if (!booking) return null;

  return (
    <>
      <PageHeader title={String(booking.title ?? "Booking")} description="Booking details, timeline, participants, payment, and admin notes placeholder." />
      <section className="grid gap-6 xl:grid-cols-2">
        <Panel title="Booking">
          <Info label="Status" value={<StatusBadge value={String(booking.status)} />} />
          <Info label="Payment" value={<StatusBadge value={String(booking.paymentStatus)} />} />
          <Info label="Schedule" value={`${formatDate(String(booking.scheduledDate))} ${booking.scheduledTime ?? ""}`} />
          <Info label="Address" value={String(booking.address ?? "N/A")} />
          <Info label="Estimated" value={formatCurrency(String(booking.estimatedPrice ?? 0))} />
          <Info label="Final" value={formatCurrency(String(booking.finalPrice ?? 0))} />
        </Panel>
        <Panel title="People and service">
          <Info label="Customer" value={String(read(booking, "customer.fullName") ?? "N/A")} />
          <Info label="Provider" value={String(read(booking, "provider.businessName") ?? "N/A")} />
          <Info label="Category" value={String(read(booking, "category.name") ?? "N/A")} />
          <Info label="Description" value={String(booking.description ?? "N/A")} />
          <Info label="Admin note" value="Placeholder for Phase 13 operations." />
        </Panel>
      </section>
    </>
  );
}

function Panel({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <section className="rounded-2xl border border-border bg-white p-6 shadow-sm">
      <h2 className="text-xl font-black">{title}</h2>
      <div className="mt-5 grid gap-3">{children}</div>
    </section>
  );
}

function Info({ label, value }: { label: string; value: React.ReactNode }) {
  return (
    <div className="rounded-2xl bg-slate-50 p-4">
      <p className="text-xs font-black uppercase text-muted">{label}</p>
      <div className="mt-1 font-bold">{value ?? "N/A"}</div>
    </div>
  );
}

function read(row: Record<string, unknown>, path: string) {
  return path.split(".").reduce<unknown>((current, key) => {
    if (current && typeof current === "object" && key in current) return (current as Record<string, unknown>)[key];
    return undefined;
  }, row);
}
