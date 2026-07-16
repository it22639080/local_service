import { axiosClient, unwrap } from "@/src/api/axiosClient";
import { endpoints } from "@/src/api/endpoints";

export async function fetchAdminCategories() {
  const response = await axiosClient.get(endpoints.categories);
  const data = unwrap<unknown>(response);
  return Array.isArray(data) ? data as Array<Record<string, unknown>> : [];
}

export async function createCategory(payload: Record<string, unknown>) {
  const response = await axiosClient.post(endpoints.categories, payload);
  return unwrap<Record<string, unknown>>(response);
}

export async function updateCategory(id: string, payload: Record<string, unknown>) {
  const response = await axiosClient.put(`${endpoints.categories}/${id}`, payload);
  return unwrap<Record<string, unknown>>(response);
}

export async function deleteCategory(id: string) {
  const response = await axiosClient.delete(`${endpoints.categories}/${id}`);
  return unwrap<Record<string, unknown>>(response);
}
