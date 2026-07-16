"use client";

import Link from "next/link";
import { ResourceTablePage } from "@/src/components/common/ResourceTablePage";
import {
  approveProvider,
  featureProvider,
  fetchProviders,
  rejectProvider,
  suspendProvider,
} from "./providersService";

export function ProvidersPage() {
  return (
    <ResourceTablePage
      title="Providers"
      description="Review provider applications, approval status, categories, and featured state."
      fetcher={async () => fetchProviders()}
      filters={[
        {
          label: "Status",
          key: "status",
          options: ["pending", "approved", "rejected", "suspended"],
        },
      ]}
      columns={[
        { key: "businessName", header: "Business" },
        { key: "user.fullName", header: "Owner" },
        { key: "categories", header: "Categories" },
        { key: "ratingAverage", header: "Rating" },
        { key: "totalReviews", header: "Reviews" },
        { key: "approvalStatus", header: "Status", type: "status" },
        { key: "isFeatured", header: "Featured" },
        { key: "createdAt", header: "Created", type: "date" },
      ]}
      actions={(row, reload) => (
        <div className="flex flex-wrap gap-2">
          <Link className="rounded-xl bg-slate-950 px-3 py-1 text-xs font-bold text-white" href={`/providers/${row.id}`}>
            View
          </Link>
          <button className="rounded-xl bg-emerald-600 px-3 py-1 text-xs font-bold text-white" onClick={() => approveProvider(String(row.id)).then(reload)} type="button">
            Approve
          </button>
          <button className="rounded-xl bg-amber-500 px-3 py-1 text-xs font-bold text-white" onClick={() => rejectProvider(String(row.id)).then(reload)} type="button">
            Reject
          </button>
          <button className="rounded-xl bg-red-600 px-3 py-1 text-xs font-bold text-white" onClick={() => suspendProvider(String(row.id)).then(reload)} type="button">
            Suspend
          </button>
          <button className="rounded-xl border border-border px-3 py-1 text-xs font-bold" onClick={() => featureProvider(String(row.id), !row.isFeatured).then(reload)} type="button">
            {row.isFeatured ? "Unfeature" : "Feature"}
          </button>
        </div>
      )}
    />
  );
}
