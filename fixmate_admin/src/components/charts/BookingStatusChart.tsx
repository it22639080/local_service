"use client";

import { Cell, Pie, PieChart, ResponsiveContainer, Tooltip } from "recharts";

const colors = ["#2563EB", "#06B6D4", "#22C55E", "#F59E0B", "#EF4444"];

export function BookingStatusChart({
  data,
}: {
  data: Array<{ name: string; value: number }>;
}) {
  return (
    <ChartCard title="Booking status">
      <ResponsiveContainer width="100%" height={240}>
        <PieChart>
          <Pie data={data} dataKey="value" innerRadius={58} outerRadius={90}>
            {data.map((entry, index) => (
              <Cell key={entry.name} fill={colors[index % colors.length]} />
            ))}
          </Pie>
          <Tooltip />
        </PieChart>
      </ResponsiveContainer>
    </ChartCard>
  );
}

function ChartCard({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <section className="rounded-2xl border border-border bg-white p-5 shadow-sm">
      <h3 className="font-black">{title}</h3>
      {children}
    </section>
  );
}
