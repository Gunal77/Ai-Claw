import { NextResponse } from "next/server";
import { openclawMessageUri } from "@/lib/openclaw";

export const runtime = "nodejs";

export async function POST(req: Request) {
  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON" }, { status: 400 });
  }

  const host = String(body.host ?? "").trim();
  const port = String(body.port ?? "18789");
  const token = String(body.token ?? "");
  const message = String(body.message ?? "");
  const channel = String(body.channel ?? "mobile_voice");

  if (!host) {
    return NextResponse.json({ error: "Missing host" }, { status: 400 });
  }
  if (!message) {
    return NextResponse.json({ error: "Missing message" }, { status: 400 });
  }

  const url = openclawMessageUri(host, port);
  const headers: Record<string, string> = { "Content-Type": "application/json" };
  if (token) headers.Authorization = `Bearer ${token}`;

  try {
    const response = await fetch(url, {
      method: "POST",
      headers,
      body: JSON.stringify({ message, channel }),
      signal: AbortSignal.timeout(30_000),
    });

    const text = await response.text();
    if (!response.ok) {
      return NextResponse.json(
        { error: `Gateway ${response.status}: ${text.slice(0, 500)}` },
        { status: 502 }
      );
    }

    try {
      return NextResponse.json(JSON.parse(text) as Record<string, unknown>);
    } catch {
      return NextResponse.json({ reply: text });
    }
  } catch (e) {
    return NextResponse.json({ error: String(e) }, { status: 502 });
  }
}
