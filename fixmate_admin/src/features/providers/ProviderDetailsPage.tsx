"use client";

import { useEffect, useState } from "react";
import { useParams } from "next/navigation";
import { PageHeader } from "@/src/components/common/PageHeader";
import { LoadingSpinner } from "@/src/components/common/LoadingSpinner";
import { ErrorState } from "@/src/components/common/ErrorState";
import { StatusBadge } from "@/src/components/common/StatusBadge";
import {
  approveProvider,
  featureProvider,
  fetchProvider,
  rejectProvider,
  suspendProvider,
} from "./providersService";

export function ProviderDetailsPage() {
  const params = useParams<{ id: string }>();
  const [provider, setProvider] = useState<Record<string, unknown> | null>(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);

  const load = () => {
    setLoading(true);
    fetchProvider(params.id)
      .then(setProvider)
      .catch((err: unknown) => setError(err instanceof Error ? err.message : "Provider failed"))
      .finally(() => setLoading(false));
  };

  useEffect(() => {
    const timer = window.setTimeout(load, 0);
    return () => window.clearTimeout(timer);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [params.id]);

  if (loading) return <LoadingSpinner />;
  if (error) return <ErrorState message={error} onRetry={load} />;
  if (!provider) return null;

  return (
    <>
      <PageHeader title={String(provider.businessName ?? "Provider")} description="Provider business, owner, service, location, and approval controls." />
      <section className="grid gap-6 xl:grid-cols-[1fr_360px]">
        <div className="rounded-2xl border border-border bg-white p-6 shadow-sm">
          <h2 className="text-xl font-black">Business information</h2>
          <div className="mt-5 grid gap-4 md:grid-cols-2">
            <Info label="Owner" value={read(provider, "user.fullName")} />
            <Info label="Email" value={read(provider, "user.email")} />
            <Info label="Bio" value={provider.bio} />
            <Info label="Experience" value={`${provider.experienceYears ?? 0} years`} />
            <Info label="Price range" value={`LKR ${provider.priceMin ?? 0} - ${provider.priceMax ?? 0}`} />
            <Info label="Address" value={provider.address} />
            <Info label="Service radius" value={`${provider.serviceRadius ?? 0} km`} />
            <Info label="Completed jobs" value={provider.completedJobs} />
          </div>
        </div>
        <aside className="rounded-2xl border border-border bg-white p-6 shadow-sm">
          <h2 className="text-xl font-black">Admin actions</h2>
          <div className="mt-4 flex flex-wrap gap-2">
            <StatusBadge value={String(provider.approvalStatus ?? "pending")} />
            <StatusBadge value={Boolean(provider.isFeatured)} />
          </div>
          <div className="mt-6 grid gap-3">
            <Action label="Approve" onClick={() => approveProvider(params.id).then(load)} />
            <Action label="Reject" onClick={() => rejectProvider(params.id).then(load)} />
            <Action label="Suspend" onClick={() => suspendProvider(params.id).then(load)} danger />
            <Action label={provider.isFeatured ? "Unfeature" : "Feature"} onClick={() => featureProvider(params.id, !provider.isFeatured).then(load)} />
          </div>
        </aside>
      </section>
    </>
  );
}

function Info({ label, value }: { label: string; value: unknown }) {
  return (
    <div className="rounded-2xl bg-slate-50 p-4">
      <p className="text-xs font-black uppercase text-muted">{label}</p>
      <p className="mt-1 font-bold">{String(value ?? "N/A")}</p>
    </div>
  );
}

function Action({ label, onClick, danger }: { label: string; onClick: () => void; danger?: boolean }) {
  return (
    <button className={danger ? "rounded-xl bg-red-600 px-4 py-2 font-bold text-white" : "rounded-xl bg-primary px-4 py-2 font-bold text-white"} onClick={onClick} type="button">
      {label}
    </button>
  );
}

function read(row: Record<string, unknown>, path: string) {
  return path.split(".").reduce<unknown>((current, key) => {
    if (current && typeof current === "object" && key in current) return (current as Record<string, unknown>)[key];
    return undefined;
  }, row);
}
