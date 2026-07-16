import { Search } from "lucide-react";

export function SearchInput({
  value,
  onChange,
  placeholder = "Search...",
}: {
  value: string;
  onChange: (value: string) => void;
  placeholder?: string;
}) {
  return (
    <label className="flex min-w-64 items-center gap-2 rounded-2xl border border-border bg-white/90 px-4 py-2.5 text-sm shadow-sm shadow-blue-100/40 focus-within:border-primary focus-within:ring-4 focus-within:ring-blue-100">
      <Search size={16} className="text-muted" />
      <input
        className="w-full bg-transparent font-semibold outline-none placeholder:font-medium"
        value={value}
        onChange={(event) => onChange(event.target.value)}
        placeholder={placeholder}
      />
    </label>
  );
}
