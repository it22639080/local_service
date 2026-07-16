export function ConfirmDialog({
  title,
  description,
  onConfirm,
  onCancel,
}: {
  title: string;
  description: string;
  onConfirm: () => void;
  onCancel: () => void;
}) {
  return (
    <div className="fixed inset-0 z-50 grid place-items-center bg-slate-950/45 p-4 backdrop-blur-sm">
      <div className="premium-panel w-full max-w-md rounded-3xl p-6">
        <h2 className="text-xl font-black">{title}</h2>
        <p className="mt-2 text-sm text-muted">{description}</p>
        <div className="mt-6 flex justify-end gap-3">
          <button className="rounded-2xl border border-border bg-white px-4 py-2 text-sm font-bold hover:bg-slate-50" onClick={onCancel} type="button">
            Cancel
          </button>
          <button className="rounded-2xl bg-red-600 px-4 py-2 text-sm font-bold text-white shadow-lg shadow-red-100 hover:bg-red-700" onClick={onConfirm} type="button">
            Confirm
          </button>
        </div>
      </div>
    </div>
  );
}
