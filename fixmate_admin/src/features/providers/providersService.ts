import { axiosClient, unwrap } from "@/src/api/axiosClient";
import { endpoints } from "@/src/api/endpoints";

export async function fetchProviders() {
  const response = await axiosClient.get(endpoints.providers);
  const data = unwrap<unknown>(response);
  return Array.isArray(data) ? data as Array<Record<string, unknown>> : [];
}

export async function fetchProvider(id: string) {
  const response = await axiosClient.get(`${endpoints.providers}/${id}`);
  return unwrap<Record<string, unknown>>(response);
}

export async function approveProvider(id: string) {
  return unwrap<Record<string, unknown>>(
    await axiosClient.patch(`${endpoints.providers}/${id}/approve`),
  );
}

export async function rejectProvider(id: string) {
  return unwrap<Record<string, unknown>>(
    await axiosClient.patch(`${endpoints.providers}/${id}/reject`),
  );
}

export async function suspendProvider(id: string) {
  return unwrap<Record<string, unknown>>(
    await axiosClient.patch(`${endpoints.providers}/${id}/suspend`),
  );
}

export async function featureProvider(id: string, isFeatured: boolean) {
  return unwrap<Record<string, unknown>>(
    await axiosClient.patch(`${endpoints.providers}/${id}/feature`, {
      isFeatured,
    }),
  );
}
