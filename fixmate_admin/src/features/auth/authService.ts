import { axiosClient, unwrap } from "@/src/api/axiosClient";
import { endpoints } from "@/src/api/endpoints";
import { AdminUser } from "./authStore";

export type LoginResponse = {
  user: AdminUser;
  tokens: {
    accessToken: string;
    refreshToken?: string;
  };
};

export async function loginAdmin(email: string, password: string) {
  const response = await axiosClient.post(endpoints.login, { email, password });
  return unwrap<LoginResponse>(response);
}

export async function fetchMe() {
  const response = await axiosClient.get(endpoints.me);
  return unwrap<AdminUser>(response);
}
