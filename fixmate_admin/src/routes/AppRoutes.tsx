import {
  BarChart3,
  BriefcaseBusiness,
  CreditCard,
  FolderKanban,
  Gem,
  Home,
  Layers3,
  MessageSquareWarning,
  Settings,
  Star,
  UserCheck,
  Users,
} from "lucide-react";

export const adminRoutes = [
  { href: "/dashboard", label: "Dashboard", icon: Home },
  { href: "/users", label: "Users", icon: Users },
  { href: "/providers", label: "Providers", icon: UserCheck },
  { href: "/bookings", label: "Bookings", icon: BriefcaseBusiness },
  { href: "/categories", label: "Categories", icon: Layers3 },
  { href: "/reviews", label: "Reviews", icon: Star },
  { href: "/payments", label: "Payments", icon: CreditCard },
  { href: "/complaints", label: "Complaints", icon: MessageSquareWarning },
  { href: "/featured-providers", label: "Featured", icon: Gem },
  { href: "/subscriptions", label: "Subscriptions", icon: BarChart3 },
  { href: "/settings-placeholder", label: "Settings", icon: Settings },
];

export const settingsRoute = { href: "/settings-placeholder", label: "Settings", icon: FolderKanban };
