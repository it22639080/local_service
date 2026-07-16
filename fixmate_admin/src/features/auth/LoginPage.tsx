"use client";

import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { LockKeyhole, Mail, ShieldCheck } from "lucide-react";
import { loginAdmin } from "./authService";
import { authStore } from "./authStore";

export function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setLoading(true);
    setError("");
    try {
      const result = await loginAdmin(email, password);
      if (result.user.role !== "ADMIN" && result.user.role !== "admin") {
        setError("Only admin users can access this dashboard.");
        return;
      }
      authStore.setTokens(
        result.tokens.accessToken,
        result.tokens.refreshToken,
      );
      authStore.setUser(result.user);
      router.replace("/dashboard");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Login failed.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <main className="grid min-h-screen bg-[radial-gradient(circle_at_top_left,#dbeafe,transparent_32%),linear-gradient(135deg,#f8fafc_0%,#ecfeff_100%)] p-6 lg:grid-cols-[1fr_480px]">
      <section className="hidden flex-col justify-between rounded-[2rem] bg-slate-950 p-10 text-white lg:flex">
        <div>
          <div className="inline-flex rounded-2xl bg-white/10 p-3 text-cyan-300">
            <ShieldCheck />
          </div>
          <h1 className="mt-8 max-w-xl text-5xl font-black tracking-tight">
            FixMate Admin
          </h1>
          <p className="mt-4 max-w-xl text-lg text-slate-300">
            Manage providers, bookings, payments, complaints, and marketplace
            quality from one clean command center.
          </p>
        </div>
        <p className="text-sm text-slate-400">
          Use the seeded admin account from your backend setup.
        </p>
      </section>
      <section className="flex items-center justify-center">
        <form
          className="w-full max-w-md rounded-[2rem] border border-border bg-white p-8 shadow-2xl shadow-slate-200/80"
          onSubmit={submit}
        >
          <p className="text-sm font-black uppercase tracking-wide text-primary">
            Secure login
          </p>
          <h2 className="mt-2 text-3xl font-black">Welcome back</h2>
          <p className="mt-2 text-sm text-muted">
            Sign in with an admin account to continue.
          </p>
          <label className="mt-8 block">
            <span className="text-sm font-bold">Email</span>
            <div className="mt-2 flex items-center gap-2 rounded-2xl border border-border px-4 py-3">
              <Mail size={18} className="text-muted" />
              <input
                className="w-full outline-none"
                onChange={(event) => setEmail(event.target.value)}
                required
                type="email"
                value={email}
              />
            </div>
          </label>
          <label className="mt-4 block">
            <span className="text-sm font-bold">Password</span>
            <div className="mt-2 flex items-center gap-2 rounded-2xl border border-border px-4 py-3">
              <LockKeyhole size={18} className="text-muted" />
              <input
                className="w-full outline-none"
                onChange={(event) => setPassword(event.target.value)}
                required
                type="password"
                value={password}
              />
            </div>
          </label>
          {error ? <p className="mt-4 text-sm font-bold text-red-600">{error}</p> : null}
          <button
            className="mt-6 w-full rounded-2xl bg-primary px-5 py-3 font-black text-white shadow-lg shadow-blue-200 disabled:opacity-60"
            disabled={loading}
            type="submit"
          >
            {loading ? "Signing in..." : "Login"}
          </button>
        </form>
      </section>
    </main>
  );
}
