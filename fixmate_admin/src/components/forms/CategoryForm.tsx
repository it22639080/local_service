"use client";

import { FormEvent, useState } from "react";

export function CategoryForm({
  initial,
  onSubmit,
}: {
  initial?: Record<string, unknown>;
  onSubmit: (payload: Record<string, unknown>) => void;
}) {
  const [name, setName] = useState(String(initial?.name ?? ""));
  const [icon, setIcon] = useState(String(initial?.icon ?? ""));
  const [description, setDescription] = useState(String(initial?.description ?? ""));
  const [isActive, setIsActive] = useState(Boolean(initial?.isActive ?? true));

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    onSubmit({ name, icon, description, isActive });
  }

  return (
    <form className="grid gap-3" onSubmit={submit}>
      <input className="rounded-xl border border-border px-4 py-2" onChange={(event) => setName(event.target.value)} placeholder="Name" required value={name} />
      <input className="rounded-xl border border-border px-4 py-2" onChange={(event) => setIcon(event.target.value)} placeholder="Icon" value={icon} />
      <textarea className="rounded-xl border border-border px-4 py-2" onChange={(event) => setDescription(event.target.value)} placeholder="Description" value={description} />
      <label className="flex items-center gap-2 text-sm font-bold">
        <input checked={isActive} onChange={(event) => setIsActive(event.target.checked)} type="checkbox" />
        Active
      </label>
      <button className="rounded-xl bg-primary px-4 py-2 font-bold text-white" type="submit">
        Save category
      </button>
    </form>
  );
}
