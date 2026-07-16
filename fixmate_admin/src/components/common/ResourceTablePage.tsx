"use client";

import { useEffect, useMemo, useState } from "react";
import { ColumnDef } from "@tanstack/react-table";
import { DataTable } from "@/src/components/tables/DataTable";
import { EmptyState } from "./EmptyState";
import { ErrorState } from "./ErrorState";
import { LoadingSpinner } from "./LoadingSpinner";
import { PageHeader } from "./PageHeader";
import { SearchInput } from "./SearchInput";
import { StatusBadge } from "./StatusBadge";
import { formatDate } from "@/src/utils/formatDate";

export type ResourceColumn = {
  key: string;
  header: string;
  type?: "text" | "status" | "date" | "money";
};

export function ResourceTablePage({
  title,
  description,
  columns,
  fetcher,
  actions,
  filters,
}: {
  title: string;
  description: string;
  columns: ResourceColumn[];
  fetcher: (params: Record<string, string>) => Promise<
    | Array<Record<string, unknown>>
    | { items: Array<Record<string, unknown>> }
  >;
  actions?: (row: Record<string, unknown>, reload: () => void) => React.ReactNode;
  filters?: Array<{ label: string; key: string; options: string[] }>;
}) {
  const [rows, setRows] = useState<Array<Record<string, unknown>>>([]);
  const [search, setSearch] = useState("");
  const [filterState, setFilterState] = useState<Record<string, string>>({});
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  const load = () => {
    setLoading(true);
    setError("");
    fetcher(cleanParams({ search, ...filterState }))
      .then((data) => setRows(Array.isArray(data) ? data : data.items))
      .catch((err: unknown) =>
        setError(err instanceof Error ? err.message : "Request failed"),
      )
      .finally(() => setLoading(false));
  };

  useEffect(() => {
    const timer = window.setTimeout(load, 0);
    return () => window.clearTimeout(timer);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [search, JSON.stringify(filterState)]);

  const tableColumns = useMemo<ColumnDef<Record<string, unknown>>[]>(() => {
    const base: ColumnDef<Record<string, unknown>>[] = columns.map((column) => ({
      header: column.header,
      cell: (info) => renderValue(info.row.original, column),
    }));
    if (!actions) return base;
    return [
      ...base,
      {
        header: "Actions",
        cell: (info) => actions(info.row.original, load),
      },
    ];
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [columns, actions]);

  return (
    <>
      <PageHeader title={title} description={description} />
      <div className="mb-5 flex flex-wrap gap-3">
        <SearchInput value={search} onChange={setSearch} />
        {filters?.map((filter) => (
          <select
            className="rounded-2xl border border-border bg-white px-4 py-2.5 text-sm font-bold"
            key={filter.key}
            onChange={(event) =>
              setFilterState((current) => ({
                ...current,
                [filter.key]: event.target.value,
              }))
            }
            value={filterState[filter.key] ?? ""}
          >
            <option value="">{filter.label}</option>
            {filter.options.map((option) => (
              <option key={option} value={option}>
                {option}
              </option>
            ))}
          </select>
        ))}
      </div>
      {loading ? (
        <LoadingSpinner />
      ) : error ? (
        <ErrorState message={error} onRetry={load} />
      ) : rows.length ? (
        <DataTable columns={tableColumns} data={rows} />
      ) : (
        <EmptyState />
      )}
    </>
  );
}

function cleanParams(params: Record<string, string>) {
  return Object.fromEntries(
    Object.entries(params)
      .map(([key, value]) => [key, value.trim()])
      .filter(([, value]) => value.length > 0),
  );
}

function renderValue(row: Record<string, unknown>, column: ResourceColumn) {
  const value = readPath(row, column.key);
  if (column.type === "status") return <StatusBadge value={String(value ?? "N/A")} />;
  if (column.type === "date") return formatDate(String(value ?? ""));
  if (column.type === "money") return `LKR ${Math.round(Number(value ?? 0))}`;
  if (typeof value === "boolean") return <StatusBadge value={value} />;
  if (Array.isArray(value)) return value.map((item) => String(item?.name ?? item)).join(", ");
  return String(value ?? "N/A");
}

function readPath(row: Record<string, unknown>, path: string): unknown {
  return path.split(".").reduce<unknown>((current, key) => {
    if (current && typeof current === "object" && key in current) {
      return (current as Record<string, unknown>)[key];
    }
    return undefined;
  }, row);
}
