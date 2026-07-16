"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { authStore } from "./authStore";
import { fetchMe } from "./authService";
import { LoadingSpinner } from "@/src/components/common/LoadingSpinner";

export function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const [ready, setReady] = useState(false);
  const [blocked, setBlocked] = useState<string | null>(null);

  useEffect(() => {
    const token = authStore.getAccessToken();
    if (!token) {
      router.replace("/login");
      return;
    }

    fetchMe()
      .then((user) => {
        if (user.role !== "ADMIN" && user.role !== "admin") {
          setBlocked("This dashboard is only available for admin users.");
          authStore.clear();
          return;
        }
        authStore.setUser(user);
        setReady(true);
      })
      .catch(() => {
        authStore.clear();
        router.replace("/login");
      });
  }, [router]);

  if (blocked) {
    return (
      <div className="grid min-h-screen place-items-center bg-background p-6">
        <div className="max-w-md rounded-3xl bg-white p-8 text-center shadow-xl">
          <h1 className="text-2xl font-black">Access denied</h1>
          <p className="mt-2 text-sm text-muted">{blocked}</p>
        </div>
      </div>
    );
  }

  if (!ready) return <LoadingSpinner label="Checking admin access..." />;
  return <>{children}</>;
}
