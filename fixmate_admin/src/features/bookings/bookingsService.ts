import { axiosClient, unwrap } from "@/src/api/axiosClient";
import { endpoints } from "@/src/api/endpoints";
import type { Paginated } from "../users/usersService";

export async function fetchBookings(params?: Record<string, string>) {
  const response = await axiosClient.get(endpoints.bookings, { params });
  return unwrap<Paginated<Record<string, unknown>>>(response);
}

export async function fetchBooking(id: string) {
  const response = await axiosClient.get(`${endpoints.bookings}/${id}`);
  return unwrap<Record<string, unknown>>(response);
}
