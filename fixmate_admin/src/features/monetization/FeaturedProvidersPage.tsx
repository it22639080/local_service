"use client";

import { ResourceTablePage } from "@/src/components/common/ResourceTablePage";
import { fetchFeaturedProviders } from "./monetizationService";

export function FeaturedProvidersPage() {
  return (
    <ResourceTablePage
      title="Featured providers"
      description="Track active featured providers and boost-driven marketplace placement."
      fetcher={fetchFeaturedProviders}
      filters={[{ label: "Boost status", key: "status", options: ["active", "expired", "cancelled"] }]}
      columns={[
        { key: "businessName", header: "Business" },
        { key: "user.fullName", header: "Owner" },
        { key: "approvalStatus", header: "Approval", type: "status" },
        { key: "isFeatured", header: "Featured" },
        { key: "ratingAverage", header: "Rating" },
        { key: "createdAt", header: "Created", type: "date" },
      ]}
    />
  );
}
