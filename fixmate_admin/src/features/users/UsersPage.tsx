"use client";

import { ResourceTablePage } from "@/src/components/common/ResourceTablePage";
import { StatusBadge } from "@/src/components/common/StatusBadge";
import { activateUser, fetchUsers, suspendUser } from "./usersService";

export function UsersPage() {
  return (
    <ResourceTablePage
      title="Users"
      description="Search, filter, activate, and suspend marketplace users."
      fetcher={fetchUsers}
      filters={[
        { label: "Role", key: "role", options: ["customer", "provider", "admin"] },
        { label: "Status", key: "status", options: ["active", "suspended"] },
      ]}
      columns={[
        { key: "fullName", header: "Name" },
        { key: "email", header: "Email" },
        { key: "phone", header: "Phone" },
        { key: "role", header: "Role", type: "status" },
        { key: "isActive", header: "Status" },
        { key: "isVerified", header: "Verified" },
        { key: "createdAt", header: "Created", type: "date" },
      ]}
      actions={(row, reload) => (
        <div className="flex gap-2">
          <StatusBadge value={Boolean(row.isActive)} />
          <button
            className="rounded-xl border border-border px-3 py-1 text-xs font-bold"
            onClick={() =>
              (row.isActive ? suspendUser : activateUser)(String(row.id)).then(reload)
            }
            type="button"
          >
            {row.isActive ? "Suspend" : "Activate"}
          </button>
        </div>
      )}
    />
  );
}
