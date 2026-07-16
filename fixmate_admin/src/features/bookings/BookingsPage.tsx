"use client";

import Link from "next/link";
import { ResourceTablePage } from "@/src/components/common/ResourceTablePage";
import { fetchBookings } from "./bookingsService";

export function BookingsPage() {
  return (
    <ResourceTablePage
      title="Bookings"
      description="Monitor booking lifecycle, schedules, payment status, and service assignments."
      fetcher={fetchBookings}
      filters={[
        {
          label: "Status",
          key: "status",
          options: ["pending", "accepted", "in_progress", "completed", "cancelled", "rejected", "disputed"],
        },
      ]}
      columns={[
        { key: "id", header: "Booking ID" },
        { key: "customer.fullName", header: "Customer" },
        { key: "provider.businessName", header: "Provider" },
        { key: "category.name", header: "Category" },
        { key: "title", header: "Title" },
        { key: "scheduledDate", header: "Scheduled", type: "date" },
        { key: "status", header: "Status", type: "status" },
        { key: "paymentStatus", header: "Payment", type: "status" },
        { key: "estimatedPrice", header: "Estimate", type: "money" },
      ]}
      actions={(row) => (
        <Link className="rounded-xl bg-slate-950 px-3 py-1 text-xs font-bold text-white" href={`/bookings/${row.id}`}>
          Details
        </Link>
      )}
    />
  );
}
