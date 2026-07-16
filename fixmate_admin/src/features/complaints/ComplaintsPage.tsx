"use client";

import { ComplaintResolveForm } from "@/src/components/forms/ComplaintResolveForm";
import { ResourceTablePage } from "@/src/components/common/ResourceTablePage";
import { fetchComplaints, resolveComplaint } from "./complaintsService";

export function ComplaintsPage() {
  return (
    <ResourceTablePage
      title="Complaints"
      description="Review disputes, add admin responses, and resolve marketplace complaints."
      fetcher={fetchComplaints}
      filters={[{ label: "Status", key: "status", options: ["open", "in_review", "resolved", "rejected"] }]}
      columns={[
        { key: "reportedBy.fullName", header: "Reported by" },
        { key: "reportedAgainst.fullName", header: "Against" },
        { key: "booking.title", header: "Booking" },
        { key: "reason", header: "Reason" },
        { key: "status", header: "Status", type: "status" },
        { key: "createdAt", header: "Created", type: "date" },
      ]}
      actions={(row, reload) => (
        <ComplaintResolveForm onSubmit={(response) => resolveComplaint(String(row.id), response).then(reload)} />
      )}
    />
  );
}
