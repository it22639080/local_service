import { cn } from "@/src/utils/cn";

const toneMap: Record<string, string> = {
  active: "bg-emerald-50 text-emerald-700 ring-emerald-200",
  approved: "bg-emerald-50 text-emerald-700 ring-emerald-200",
  completed: "bg-emerald-50 text-emerald-700 ring-emerald-200",
  paid: "bg-emerald-50 text-emerald-700 ring-emerald-200",
  cash: "bg-cyan-50 text-cyan-700 ring-cyan-200",
  pending: "bg-amber-50 text-amber-700 ring-amber-200",
  open: "bg-amber-50 text-amber-700 ring-amber-200",
  in_review: "bg-blue-50 text-blue-700 ring-blue-200",
  suspended: "bg-red-50 text-red-700 ring-red-200",
  rejected: "bg-red-50 text-red-700 ring-red-200",
  cancelled: "bg-red-50 text-red-700 ring-red-200",
  failed: "bg-red-50 text-red-700 ring-red-200",
};

export function StatusBadge({ value }: { value?: string | boolean | null }) {
  const label =
    typeof value === "boolean" ? (value ? "Active" : "Suspended") : value ?? "N/A";
  const key = String(label).toLowerCase().replaceAll(" ", "_");
  return (
    <span
      className={cn(
        "inline-flex rounded-full px-3 py-1.5 text-xs font-black capitalize shadow-sm ring-1",
        toneMap[key] ?? "bg-slate-50 text-slate-700 ring-slate-200",
      )}
    >
      {String(label).replaceAll("_", " ")}
    </span>
  );
}
