export function ProviderApprovalModal({
  title,
  onApprove,
  onReject,
}: {
  title: string;
  onApprove: () => void;
  onReject: () => void;
}) {
  return (
    <div className="rounded-2xl border border-border bg-white p-4">
      <p className="font-black">{title}</p>
      <div className="mt-4 flex gap-2">
        <button className="rounded-xl bg-emerald-600 px-4 py-2 text-sm font-bold text-white" onClick={onApprove} type="button">
          Approve
        </button>
        <button className="rounded-xl bg-red-600 px-4 py-2 text-sm font-bold text-white" onClick={onReject} type="button">
          Reject
        </button>
      </div>
    </div>
  );
}
