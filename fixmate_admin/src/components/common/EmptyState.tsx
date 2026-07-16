export function EmptyState({
  title = "No records found",
  description = "Try changing filters or search terms.",
}: {
  title?: string;
  description?: string;
}) {
  return (
    <div className="premium-panel rounded-3xl border-dashed p-10 text-center">
      <div className="premium-gradient mx-auto mb-4 flex h-14 w-14 items-center justify-center rounded-2xl text-white shadow-lg shadow-blue-100">
        <span className="text-2xl">+</span>
      </div>
      <p className="text-lg font-black">{title}</p>
      <p className="mt-2 text-sm text-muted">{description}</p>
    </div>
  );
}
