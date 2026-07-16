"use client";

import { ResourceTablePage } from "@/src/components/common/ResourceTablePage";
import { fetchSubscriptions } from "./monetizationService";

export function SubscriptionsPage() {
  return (
    <ResourceTablePage
      title="Subscriptions"
      description="Monitor provider subscription placeholders, active plans, payment IDs, and periods."
      fetcher={fetchSubscriptions}
      filters={[{ label: "Status", key: "status", options: ["active", "expired", "cancelled", "pending"] }]}
      columns={[
        { key: "provider.businessName", header: "Provider" },
        { key: "planName", header: "Plan" },
        { key: "amount", header: "Amount", type: "money" },
        { key: "status", header: "Status", type: "status" },
        { key: "startsAt", header: "Starts", type: "date" },
        { key: "endsAt", header: "Ends", type: "date" },
        { key: "paymentId", header: "Payment ID" },
      ]}
    />
  );
}
