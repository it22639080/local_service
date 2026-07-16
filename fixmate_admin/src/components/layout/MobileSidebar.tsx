"use client";

import Link from "next/link";
import { X } from "lucide-react";
import { adminRoutes } from "@/src/routes/AppRoutes";

export function MobileSidebar({
  open,
  onClose,
}: {
  open: boolean;
  onClose: () => void;
}) {
  if (!open) return null;
  return (
    <div className="fixed inset-0 z-50 lg:hidden">
      <button className="absolute inset-0 bg-slate-950/50" onClick={onClose} type="button" />
      <aside className="relative h-full w-80 max-w-[88vw] bg-slate-950 p-5 text-white">
        <div className="flex items-center justify-between">
          <p className="font-black">FixMate Admin</p>
          <button onClick={onClose} type="button">
            <X />
          </button>
        </div>
        <nav className="mt-6 space-y-1">
          {adminRoutes.map((route) => {
            const Icon = route.icon;
            return (
              <Link
                className="flex items-center gap-3 rounded-2xl px-4 py-3 text-sm font-bold text-slate-200 hover:bg-white/10"
                href={route.href}
                key={route.href}
                onClick={onClose}
              >
                <Icon size={18} />
                {route.label}
              </Link>
            );
          })}
        </nav>
      </aside>
    </div>
  );
}
