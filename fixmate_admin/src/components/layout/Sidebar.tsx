"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { adminRoutes } from "@/src/routes/AppRoutes";
import { cn } from "@/src/utils/cn";

export function Sidebar() {
  const pathname = usePathname();
  return (
    <aside className="sticky top-0 hidden h-screen w-72 shrink-0 overflow-y-auto bg-slate-950 p-5 text-white shadow-2xl shadow-slate-950/20 lg:block">
      <div className="premium-gradient rounded-3xl p-5 shadow-xl shadow-blue-950/30">
        <p className="text-sm font-black uppercase tracking-wide text-cyan-100">
          FixMate
        </p>
        <h1 className="mt-1 text-2xl font-black">Admin Console</h1>
        <p className="mt-3 text-xs font-semibold text-white/75">
          Platform command center
        </p>
      </div>
      <nav className="mt-6 space-y-1">
        {adminRoutes.map((route) => {
          const active = pathname === route.href || pathname.startsWith(`${route.href}/`);
          const Icon = route.icon;
          return (
            <Link
              className={cn(
                "flex items-center gap-3 rounded-2xl px-4 py-3 text-sm font-bold text-slate-300 transition hover:bg-white/10 hover:text-white",
                active && "premium-gradient text-white shadow-lg shadow-blue-950/30",
              )}
              href={route.href}
              key={route.href}
            >
              <Icon size={18} />
              {route.label}
            </Link>
          );
        })}
      </nav>
    </aside>
  );
}
