"use client";

import { AdminLayout } from "@/src/components/layout/AdminLayout";
import { ProtectedRoute } from "@/src/features/auth/ProtectedRoute";

export default function Layout({ children }: { children: React.ReactNode }) {
  return (
    <ProtectedRoute>
      <AdminLayout>{children}</AdminLayout>
    </ProtectedRoute>
  );
}
