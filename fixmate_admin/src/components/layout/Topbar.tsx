"use client";

import { LogOut, Menu, Search, ShieldCheck } from "lucide-react";
import { useRouter } from "next/navigation";
import { authStore } from "@/src/features/auth/authStore";

export function Topbar({ onMenu }: { onMenu: () => void }) {
  const router = useRouter();
  const user = authStore.getUser();
  return (
    <header className="sticky top-0 z-30 border-b border-white/70 bg-background/80 px-4 py-4 backdrop-blur-xl xl:px-8">
      <div className="flex items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <button className="rounded-xl border border-border bg-white p-2 lg:hidden" onClick={onMenu} type="button">
            <Menu size={20} />
          </button>
          <div>
            <p className="text-sm font-bold text-muted">Marketplace operations</p>
            <p className="font-black">Control center</p>
          </div>
        </div>
        <div className="flex items-center gap-3">
          <div className="hidden items-center gap-2 rounded-2xl border border-border bg-white/80 px-3 py-2 text-sm font-semibold text-muted shadow-sm md:flex">
            <Search size={16} />
            Search coming soon
          </div>
          <div className="hidden items-center gap-2 rounded-2xl border border-border bg-white px-3 py-2 text-sm font-bold shadow-sm sm:flex">
            <ShieldCheck size={16} className="text-primary" />
            {user?.fullName ?? "Admin"}
          </div>
          <button
            className="rounded-2xl bg-slate-950 px-4 py-2 text-sm font-bold text-white shadow-lg shadow-slate-300/60 hover:bg-slate-800"
            onClick={() => {
              authStore.clear();
              router.replace("/login");
            }}
            type="button"
          >
            <LogOut className="inline" size={16} /> Logout
          </button>
        </div>
      </div>
    </header>
  );
}
