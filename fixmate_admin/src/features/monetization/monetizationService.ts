import { axiosClient, unwrap } from "@/src/api/axiosClient";
import { endpoints } from "@/src/api/endpoints";
import type { Paginated } from "../users/usersService";

export async function fetchFeaturedProviders(params?: Record<string, string>) {
  const response = await axiosClient.get(endpoints.featuredProviders, { params });
  return unwrap<Paginated<Record<string, unknown>>>(response);
}

export async function fetchSubscriptions(params?: Record<string, string>) {
  const response = await axiosClient.get(endpoints.subscriptions, { params });
  return unwrap<Paginated<Record<string, unknown>>>(response);
}
