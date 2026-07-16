"use client";

import { useState } from "react";
import { CategoryForm } from "@/src/components/forms/CategoryForm";
import { ResourceTablePage } from "@/src/components/common/ResourceTablePage";
import {
  createCategory,
  deleteCategory,
  fetchAdminCategories,
  updateCategory,
} from "./categoriesService";

export function CategoriesPage() {
  const [editing, setEditing] = useState<Record<string, unknown> | null>(null);
  const [refreshKey, setRefreshKey] = useState(0);
  return (
    <div className="grid gap-6 xl:grid-cols-[380px_1fr]">
      <section className="rounded-2xl border border-border bg-white p-5 shadow-sm">
        <h2 className="text-xl font-black">{editing ? "Edit category" : "Add category"}</h2>
        <div className="mt-4">
          <CategoryForm
            initial={editing ?? undefined}
            onSubmit={(payload) => {
              const action = editing?.id
                ? updateCategory(String(editing.id), payload)
                : createCategory(payload);
              action.then(() => {
                setEditing(null);
                setRefreshKey((key) => key + 1);
              });
            }}
          />
        </div>
      </section>
      <div key={refreshKey}>
        <ResourceTablePage
          title="Categories"
          description="Create, update, enable, disable, and remove marketplace service categories."
          fetcher={async () => fetchAdminCategories()}
          columns={[
            { key: "name", header: "Name" },
            { key: "icon", header: "Icon" },
            { key: "description", header: "Description" },
            { key: "isActive", header: "Active" },
            { key: "createdAt", header: "Created", type: "date" },
          ]}
          actions={(row, reload) => (
            <div className="flex gap-2">
              <button className="rounded-xl border border-border px-3 py-1 text-xs font-bold" onClick={() => setEditing(row)} type="button">
                Edit
              </button>
              <button className="rounded-xl bg-red-600 px-3 py-1 text-xs font-bold text-white" onClick={() => deleteCategory(String(row.id)).then(reload)} type="button">
                Delete
              </button>
            </div>
          )}
        />
      </div>
    </div>
  );
}
