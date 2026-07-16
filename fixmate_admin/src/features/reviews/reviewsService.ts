import { axiosClient, unwrap } from "@/src/api/axiosClient";
import { endpoints } from "@/src/api/endpoints";
import type { Paginated } from "../users/usersService";

export async function fetchReviews(params?: Record<string, string>) {
  const response = await axiosClient.get(endpoints.reviews, { params });
  return unwrap<Paginated<Record<string, unknown>>>(response);
}

export async function hideReview(id: string) {
  return unwrap<Record<string, unknown>>(
    await axiosClient.patch(`${endpoints.reviews}/${id}/hide`),
  );
}

export async function deleteReview(id: string) {
  return unwrap<Record<string, unknown>>(
    await axiosClient.delete(`${endpoints.reviews}/${id}`),
  );
}
