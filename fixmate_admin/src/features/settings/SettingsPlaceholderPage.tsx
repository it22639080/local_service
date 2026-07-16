import { PageHeader } from "@/src/components/common/PageHeader";

export function SettingsPlaceholderPage() {
  return (
    <>
      <PageHeader
        title="Settings"
        description="Platform settings, roles, commissions, and policy controls can be added after the admin dashboard stabilizes."
      />
      <section className="rounded-2xl border border-border bg-white p-8 shadow-sm">
        <h2 className="text-xl font-black">Settings placeholder</h2>
        <p className="mt-2 text-sm text-muted">
          This page is intentionally reserved for Phase 13+ configuration.
        </p>
      </section>
    </>
  );
}
