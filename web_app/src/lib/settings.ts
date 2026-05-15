import type { OpenClawSettings } from "./openclaw";

const KEYS = {
  host: "oc_host",
  port: "oc_port",
  token: "oc_token",
} as const;

export function loadOpenClawSettings(): OpenClawSettings {
  if (typeof window === "undefined") {
    return { host: "", port: "18789", token: "" };
  }
  return {
    host: localStorage.getItem(KEYS.host) ?? "",
    port: localStorage.getItem(KEYS.port) ?? "18789",
    token: localStorage.getItem(KEYS.token) ?? "",
  };
}

export function saveOpenClawSettings(s: OpenClawSettings): void {
  localStorage.setItem(KEYS.host, s.host.trim());
  localStorage.setItem(KEYS.port, s.port.trim() || "18789");
  localStorage.setItem(KEYS.token, s.token.trim());
}
