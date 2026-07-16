"use client";

import { useState } from "react";
import { MobileSidebar } from "./MobileSidebar";
import { Sidebar } from "./Sidebar";
import { Topbar } from "./Topbar";

export function AdminLayout({ children }: { children: React.ReactNode }) {
  const [open, setOpen] = useState(false);
  return (
    <div className="flex min-h-screen bg-[radial-gradient(circle_at_top_left,rgba(37,99,235,0.08),transparent_32%),linear-gradient(180deg,#f8fafc,#eef6ff_72%,#f8fafc)] text-foreground">
      <Sidebar />
      <MobileSidebar open={open} onClose={() => setOpen(false)} />
      <div className="min-w-0 flex-1">
        <Topbar onMenu={() => setOpen(true)} />
        <main className="page-shell px-4 py-6 xl:px-8">{children}</main>
      </div>
    </div>
  );
}
