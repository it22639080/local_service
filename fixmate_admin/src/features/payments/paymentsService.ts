import { axiosClient, unwrap } from "@/src/api/axiosClient";
import { endpoints } from "@/src/api/endpoints";
import type { Paginated } from "../users/usersService";

export async function fetchPayments(params?: Record<string, string>) {
  const response = await axiosClient.get(endpoints.payments, { params });
  return unwrap<Paginated<Record<string, unknown>>>(response);
}

export async function fetchRevenue() {
  const response = await axiosClient.get(endpoints.revenue);
  return unwrap<Record<string, unknown>>(response);
}
