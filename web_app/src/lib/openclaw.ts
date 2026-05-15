/** Mirrors mobile_app/lib/services/openclaw_service.dart (+ web proxy for CORS). */

export function openclawMessageUri(hostOrUrl: string, portStr: string): string {
  const raw = hostOrUrl.trim();
  if (raw.includes("://")) {
    const base = raw.endsWith("/") ? raw : `${raw}/`;
    return new URL("api/agent/message", base).href;
  }
  const port = parseInt(portStr.trim(), 10) || 18789;
  return `http://${raw}:${port}/api/agent/message`;
}

export function openclawUsesLoopbackHost(hostOrUrl: string): boolean {
  const t = hostOrUrl.trim();
  if (!t) return false;
  if (t.includes("://")) {
    try {
      const h = new URL(t).hostname;
      return h === "127.0.0.1" || h.toLowerCase() === "localhost";
    } catch {
      return false;
    }
  }
  return t === "127.0.0.1" || t.toLowerCase() === "localhost";
}

function displayTarget(hostOrUrl: string, portStr: string): string {
  const h = hostOrUrl.trim();
  if (h.includes("://")) return h;
  return `${h}:${portStr.trim()}`;
}

export function formatOpenClawConnectionError(host: string, port: string): string {
  const display = displayTarget(host, port);
  const loopback = openclawUsesLoopbackHost(host);
  const loopbackHint = loopback
    ? "That address points at this machine’s loopback, not a remote OpenClaw server. Use your gateway’s LAN IP or a public https:// URL. "
    : "";
  const emuOnly =
    host.trim() === "10.0.2.2"
      ? "10.0.2.2 is only for Android emulator→host. On a real phone use the PC LAN IP or a hosted URL. "
      : "";
  const fullUrl = host.includes("://");
  const tail = fullUrl
    ? "Check the server, DNS/TLS, firewall, and auth token if you use one."
    : "On the PC run: openclaw status. For a home PC, this browser and the gateway must reach each other (same Wi-Fi LAN IP, VPN like Tailscale, or host OpenClaw on the internet and paste https://… here).";
  return `${loopbackHint}${emuOnly}Could not reach OpenClaw at ${display}. ${tail}`;
}

export type OpenClawSettings = {
  host: string;
  port: string;
  token: string;
};

function extractReply(data: Record<string, unknown>): string {
  return (
    (data.reply as string) ??
    (data.message as string) ??
    (data.text as string) ??
    "Done."
  );
}

/** Browser calls same-origin API route so LAN / http gateways work without CORS. */
export async function sendOpenClawMessage(
  text: string,
  settings: OpenClawSettings
): Promise<string> {
  const host = (settings.host ?? "").trim();
  const port = (settings.port ?? "18789").trim();
  const token = (settings.token ?? "").trim();

  if (!host) {
    return (
      "Open Settings and set Gateway host or URL.\n\n" +
      "• Same room as your PC: use its Wi-Fi IPv4 (Windows: ipconfig → e.g. 192.168.1.5). " +
      "Do not use 127.0.0.1 on a phone.\n" +
      "• Android emulator to PC: try 10.0.2.2 with port 18789.\n" +
      "• Anyone, anywhere: deploy OpenClaw on a server with HTTPS and paste the base URL " +
      "(e.g. https://your-domain.com). Port below is ignored for full URLs."
    );
  }

  try {
    const response = await fetch("/api/openclaw", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        message: text,
        channel: "mobile_voice",
        host,
        port,
        token,
      }),
      signal: AbortSignal.timeout(35_000),
    });

    const data = (await response.json()) as Record<string, unknown>;

    if (!response.ok) {
      const detail = typeof data.error === "string" ? ` (${data.error})` : "";
      return formatOpenClawConnectionError(host, port) + detail;
    }

    return extractReply(data);
  } catch {
    return formatOpenClawConnectionError(host, port);
  }
}
