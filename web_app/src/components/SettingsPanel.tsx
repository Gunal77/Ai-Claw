"use client";

import type { CSSProperties } from "react";
import { useEffect, useState } from "react";
import { openclawUsesLoopbackHost } from "@/lib/openclaw";
import { loadOpenClawSettings, saveOpenClawSettings } from "@/lib/settings";

export function SettingsPanel() {
  const [host, setHost] = useState("");
  const [port, setPort] = useState("18789");
  const [token, setToken] = useState("");
  const [saved, setSaved] = useState(false);
  const [status, setStatus] = useState("");

  useEffect(() => {
    const s = loadOpenClawSettings();
    setHost(s.host);
    setPort(s.port);
    setToken(s.token);
  }, []);

  async function save() {
    const h = host.trim();
    if (openclawUsesLoopbackHost(h)) {
      const ok = window.confirm(
        "127.0.0.1 / localhost in this browser means the machine running this tab—not a remote OpenClaw server (unless the gateway runs on the same computer).\n\n" +
          "Use your gateway LAN IP or an https:// URL. Save anyway?"
      );
      if (!ok) return;
    }
    saveOpenClawSettings({ host: h, port: port.trim() || "18789", token: token.trim() });
    setSaved(true);
    setStatus("Settings saved!");
    setTimeout(() => {
      setSaved(false);
      setStatus("");
    }, 2000);
  }

  return (
    <div style={{ padding: 20, overflow: "auto", height: "100%" }}>
      <header
        style={{
          fontWeight: 600,
          fontSize: 17,
          marginBottom: 16,
          borderBottom: "1px solid var(--border)",
          paddingBottom: 12,
        }}
      >
        SETTINGS
      </header>

      <div style={{ color: "#ff5a36", fontSize: 11, fontWeight: 700, letterSpacing: 1.6, marginBottom: 12 }}>
        OPENCLAW GATEWAY
      </div>
      <p style={{ color: "#9ca3af", fontSize: 12, lineHeight: 1.45, margin: "0 0 10px" }}>
        This app talks to an OpenClaw gateway that you (or your org) run. Each browser stores its own gateway
        address—there is no single public server built in.
      </p>
      <p style={{ color: "#6b7280", fontSize: 12, lineHeight: 1.45, margin: "0 0 12px" }}>
        • Next to your PC on Wi-Fi: type the PC IPv4 from ipconfig (e.g. 192.168.1.5), port 18789. Not 127.0.0.1 on
        another device.
        <br />• Android emulator: 10.0.2.2:18789.
        <br />• Remote users: host a gateway with HTTPS and paste the base URL (e.g. https://gw.example.com).
      </p>

      <label style={lbl}>Gateway host or base URL</label>
      <input
        value={host}
        onChange={(e) => setHost(e.target.value)}
        placeholder="192.168.1.5 or https://your-gateway.example.com"
        style={inp}
      />

      <label style={{ ...lbl, marginTop: 12 }}>Gateway port</label>
      <input
        value={port}
        onChange={(e) => setPort(e.target.value)}
        placeholder="18789 (ignored if URL starts with http)"
        inputMode="numeric"
        style={inp}
      />

      <label style={{ ...lbl, marginTop: 12 }}>Auth token (optional)</label>
      <input
        type="password"
        value={token}
        onChange={(e) => setToken(e.target.value)}
        placeholder="From the Web UI URL after #token="
        style={inp}
      />
      <p style={{ color: "#4b5563", fontSize: 12, lineHeight: 1.5, marginTop: 8 }}>
        Find your token in the Control UI (browser):
        <br />
        http://&lt;your-pc-ip&gt;:18789/#token=YOUR_TOKEN
      </p>

      <div style={{ color: "#ff5a36", fontSize: 11, fontWeight: 700, letterSpacing: 1.6, margin: "24px 0 12px" }}>
        VOICE
      </div>
      <Row label="Language" value="English (India)" />
      <Row label="Speech rate" value="Normal (browser TTS)" />
      <Row label="STT engine" value="Web Speech API (Chrome)" />

      <div style={{ color: "#ff5a36", fontSize: 11, fontWeight: 700, letterSpacing: 1.6, margin: "24px 0 12px" }}>
        ABOUT
      </div>
      <Row label="App version" value="1.0.0 (web)" />
      <Row label="OpenClaw target" value="2026.5.x" />
      <Row label="Project" value="ai-claw/web_app" />

      <button
        type="button"
        onClick={() => void save()}
        style={{
          marginTop: 32,
          width: "100%",
          height: 52,
          borderRadius: 14,
          border: "none",
          background: saved ? "#1ecfb0" : "#ff5a36",
          color: "#fff",
          fontWeight: 700,
          fontSize: 14,
          letterSpacing: 1.2,
          cursor: "pointer",
          fontFamily: "inherit",
        }}
      >
        {saved ? "✓  SAVED" : "SAVE SETTINGS"}
      </button>
      {status && (
        <p style={{ textAlign: "center", color: "#1ecfb0", fontSize: 13, marginTop: 10 }}>{status}</p>
      )}
    </div>
  );
}

const lbl: CSSProperties = {
  display: "block",
  color: "#9ca3af",
  fontSize: 12,
  fontWeight: 600,
  marginBottom: 6,
};

const inp: CSSProperties = {
  width: "100%",
  padding: "12px 14px",
  borderRadius: 10,
  border: "1px solid var(--border)",
  background: "var(--bg-card)",
  color: "var(--text-primary)",
  fontFamily: "inherit",
  fontSize: 14,
};

function Row({ label, value }: { label: string; value: string }) {
  return (
    <div style={{ display: "flex", justifyContent: "space-between", padding: "8px 0", fontSize: 13 }}>
      <span style={{ color: "#6b7280" }}>{label}</span>
      <span style={{ color: "#9ca3af" }}>{value}</span>
    </div>
  );
}
