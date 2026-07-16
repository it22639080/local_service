export function PageHeader({
  title,
  description,
  action,
}: {
  title: string;
  description: string;
  action?: React.ReactNode;
}) {
  return (
    <div className="mb-6 flex flex-col justify-between gap-4 rounded-3xl border border-white/80 bg-white/55 p-5 shadow-sm backdrop-blur sm:flex-row sm:items-end">
      <div>
        <p className="text-sm font-bold uppercase tracking-wide text-primary">
          FixMate Admin
        </p>
        <h1 className="mt-1 bg-gradient-to-r from-slate-950 via-blue-900 to-cyan-700 bg-clip-text text-3xl font-black tracking-tight text-transparent">
          {title}
        </h1>
        <p className="mt-2 max-w-3xl text-sm text-muted">{description}</p>
      </div>
      {action}
    </div>
  );
}
