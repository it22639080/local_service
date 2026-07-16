"use client";

import { useEffect, useState } from "react";
import { RevenueChart } from "@/src/components/charts/RevenueChart";
import { ResourceTablePage } from "@/src/components/common/ResourceTablePage";
import { StatCard } from "@/src/components/common/StatCard";
import { formatCurrency } from "@/src/utils/formatCurrency";
import { BadgeDollarSign, Banknote, CreditCard, WalletCards } from "lucide-react";
import { fetchPayments, fetchRevenue } from "./paymentsService";

export function PaymentsPage() {
  const [revenue, setRevenue] = useState<Record<string, unknown> | null>(null);
  useEffect(() => {
    fetchRevenue().then(setRevenue).catch(() => setRevenue(null));
  }, []);

  return (
    <>
      {revenue ? (
        <section className="mb-6 grid gap-4 md:grid-cols-4">
          <StatCard label="Total revenue" value={formatCurrency(Number(revenue.totalRevenue ?? 0))} icon={BadgeDollarSign} />
          <StatCard label="Commission" value={formatCurrency(Number(revenue.platformCommission ?? 0))} icon={WalletCards} />
          <StatCard label="Provider payouts" value={formatCurrency(Number(revenue.providerPayouts ?? 0))} icon={Banknote} />
          <StatCard label="Online payments" value={String(revenue.onlinePayments ?? 0)} icon={CreditCard} />
        </section>
      ) : null}
      {Array.isArray(revenue?.chart) ? <div className="mb-6"><RevenueChart data={revenue.chart as Array<{ name: string; total: number }>} /></div> : null}
      <ResourceTablePage
        title="Payments"
        description="Audit payment records, commissions, provider amounts, methods, and transaction IDs."
        fetcher={fetchPayments}
        filters={[
          { label: "Status", key: "status", options: ["pending", "cash", "paid", "failed", "refunded", "cancelled"] },
          { label: "Method", key: "method", options: ["cash", "stripe", "payhere"] },
        ]}
        columns={[
          { key: "id", header: "Payment ID" },
          { key: "booking.title", header: "Booking" },
          { key: "customer.fullName", header: "Customer" },
          { key: "provider.businessName", header: "Provider" },
          { key: "amount", header: "Amount", type: "money" },
          { key: "platformCommission", header: "Commission", type: "money" },
          { key: "providerAmount", header: "Provider amount", type: "money" },
          { key: "paymentMethod", header: "Method", type: "status" },
          { key: "paymentStatus", header: "Status", type: "status" },
          { key: "paidAt", header: "Paid", type: "date" },
        ]}
      />
    </>
  );
}
