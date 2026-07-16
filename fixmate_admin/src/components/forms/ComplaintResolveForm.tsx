"use client";

import { FormEvent, useState } from "react";

export function ComplaintResolveForm({
  onSubmit,
}: {
  onSubmit: (response: string) => void;
}) {
  const [response, setResponse] = useState("");
  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    onSubmit(response);
  }
  return (
    <form className="flex gap-2" onSubmit={submit}>
      <input className="min-w-0 flex-1 rounded-xl border border-border px-3 py-2" onChange={(event) => setResponse(event.target.value)} placeholder="Admin response" value={response} />
      <button className="rounded-xl bg-primary px-4 py-2 text-sm font-bold text-white" type="submit">
        Resolve
      </button>
    </form>
  );
}
