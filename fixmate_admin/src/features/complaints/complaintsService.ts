import { axiosClient, unwrap } from "@/src/api/axiosClient";
import { endpoints } from "@/src/api/endpoints";
import type { Paginated } from "../users/usersService";

export async function fetchComplaints(params?: Record<string, string>) {
  const response = await axiosClient.get(endpoints.complaints, { params });
  return unwrap<Paginated<Record<string, unknown>>>(response);
}

export async function resolveComplaint(id: string, adminResponse: string) {
  return unwrap<Record<string, unknown>>(
    await axiosClient.patch(`${endpoints.complaints}/${id}/resolve`, {
      status: "resolved",
      adminResponse,
    }),
  );
}
