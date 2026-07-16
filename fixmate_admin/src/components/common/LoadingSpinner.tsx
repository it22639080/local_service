export function LoadingSpinner({ label = "Loading..." }: { label?: string }) {
  return (
    <div className="premium-panel flex min-h-52 items-center justify-center rounded-3xl">
      <div className="text-center">
        <div className="mx-auto h-10 w-10 animate-spin rounded-full border-4 border-blue-100 border-t-primary shadow-lg shadow-blue-100" />
        <p className="mt-3 text-sm font-semibold text-muted">{label}</p>
        <div className="mx-auto mt-4 h-2 w-44 overflow-hidden rounded-full bg-blue-50">
          <div className="h-full w-1/2 animate-pulse rounded-full bg-gradient-to-r from-primary to-secondary" />
        </div>
      </div>
    </div>
  );
}
