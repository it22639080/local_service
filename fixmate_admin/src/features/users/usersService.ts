import { axiosClient, unwrap } from "@/src/api/axiosClient";
import { endpoints } from "@/src/api/endpoints";

export type Paginated<T> = {
  items: T[];
  pagination: { page: number; limit: number; total: number; totalPages: number };
};

export async function fetchUsers(params?: Record<string, string>) {
  const response = await axiosClient.get(endpoints.users, { params });
  return unwrap<Paginated<Record<string, unknown>>>(response);
}

export async function fetchUser(id: string) {
  const response = await axiosClient.get(`${endpoints.users}/${id}`);
  return unwrap<Record<string, unknown>>(response);
}

export async function activateUser(id: string) {
  const response = await axiosClient.patch(`${endpoints.users}/${id}/activate`);
  return unwrap<Record<string, unknown>>(response);
}

export async function suspendUser(id: string) {
  const response = await axiosClient.patch(`${endpoints.users}/${id}/suspend`);
  return unwrap<Record<string, unknown>>(response);
}
