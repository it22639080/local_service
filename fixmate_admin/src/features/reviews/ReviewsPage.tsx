"use client";

import { ResourceTablePage } from "@/src/components/common/ResourceTablePage";
import { deleteReview, fetchReviews, hideReview } from "./reviewsService";

export function ReviewsPage() {
  return (
    <ResourceTablePage
      title="Reviews"
      description="Moderate marketplace reviews and hide or delete fake content."
      fetcher={fetchReviews}
      filters={[{ label: "Visibility", key: "status", options: ["visible", "hidden"] }]}
      columns={[
        { key: "booking.provider.businessName", header: "Provider" },
        { key: "user.fullName", header: "Customer" },
        { key: "rating", header: "Rating" },
        { key: "comment", header: "Comment" },
        { key: "isHidden", header: "Hidden" },
        { key: "createdAt", header: "Date", type: "date" },
      ]}
      actions={(row, reload) => (
        <div className="flex gap-2">
          <button className="rounded-xl border border-border px-3 py-1 text-xs font-bold" onClick={() => hideReview(String(row.id)).then(reload)} type="button">
            Hide
          </button>
          <button className="rounded-xl bg-red-600 px-3 py-1 text-xs font-bold text-white" onClick={() => deleteReview(String(row.id)).then(reload)} type="button">
            Delete
          </button>
        </div>
      )}
    />
  );
}
