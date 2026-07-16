"use client";

import {
  ColumnDef,
  flexRender,
  getCoreRowModel,
  useReactTable,
} from "@tanstack/react-table";
import { motion } from "framer-motion";
import { EmptyState } from "../common/EmptyState";

export function DataTable<T>({
  data,
  columns,
}: {
  data: T[];
  columns: ColumnDef<T>[];
}) {
  // eslint-disable-next-line react-hooks/incompatible-library
  const table = useReactTable({
    data,
    columns,
    getCoreRowModel: getCoreRowModel(),
  });

  if (!data.length) return <EmptyState />;

  return (
    <div className="premium-panel overflow-x-auto rounded-3xl">
      <table className="min-w-full divide-y divide-border text-sm">
        <thead className="sticky top-0 bg-slate-50/90 backdrop-blur">
          {table.getHeaderGroups().map((group) => (
            <tr key={group.id}>
              {group.headers.map((header) => (
                <th
                  className="px-4 py-3 text-left text-xs font-black uppercase tracking-wide text-muted"
                  key={header.id}
                >
                  {header.isPlaceholder
                    ? null
                    : flexRender(
                        header.column.columnDef.header,
                        header.getContext(),
                      )}
                </th>
              ))}
            </tr>
          ))}
        </thead>
        <tbody className="divide-y divide-border bg-white/70">
          {table.getRowModel().rows.map((row) => (
            <motion.tr
              className="transition hover:bg-blue-50/60"
              initial={{ opacity: 0, y: 6 }}
              animate={{ opacity: 1, y: 0 }}
              key={row.id}
            >
              {row.getVisibleCells().map((cell) => (
                <td className="whitespace-nowrap px-4 py-3" key={cell.id}>
                  {flexRender(cell.column.columnDef.cell, cell.getContext())}
                </td>
              ))}
            </motion.tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
