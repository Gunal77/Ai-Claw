"use client";

import { useState } from "react";
import { VoicePanel } from "@/components/VoicePanel";
import { ChartPanel } from "@/components/ChartPanel";
import { SettingsPanel } from "@/components/SettingsPanel";

export default function Home() {
  const [tab, setTab] = useState(0);

  return (
    <div
      style={{
        minHeight: "100dvh",
        display: "flex",
        flexDirection: "column",
        background: "var(--bg-dark)",
      }}
    >
      <main style={{ flex: 1, minHeight: 0, display: "flex", flexDirection: "column" }}>
        <div style={{ display: tab === 0 ? "flex" : "none", flex: 1, minHeight: 0, flexDirection: "column" }}>
          <VoicePanel />
        </div>
        <div style={{ display: tab === 1 ? "block" : "none", flex: 1, minHeight: 0 }}>
          <ChartPanel />
        </div>
        <div style={{ display: tab === 2 ? "block" : "none", flex: 1, minHeight: 0 }}>
          <SettingsPanel />
        </div>
      </main>

      <nav
        style={{
          display: "flex",
          borderTop: "1px solid var(--border)",
          background: "var(--bg-card)",
          paddingBottom: "env(safe-area-inset-bottom, 0)",
        }}
      >
        {(
          [
            { id: 0, label: "VOICE", icon: "🎤" },
            { id: 1, label: "CHART", icon: "🌳" },
            { id: 2, label: "SETTINGS", icon: "⚙" },
          ] as const
        ).map((item) => {
          const on = tab === item.id;
          return (
            <button
              key={item.id}
              type="button"
              onClick={() => setTab(item.id)}
              style={{
                flex: 1,
                display: "flex",
                flexDirection: "column",
                alignItems: "center",
                gap: 4,
                padding: "10px 8px",
                border: "none",
                background: "transparent",
                cursor: "pointer",
                color: on ? "#ff5a36" : "#4b5563",
                fontFamily: "inherit",
                fontSize: 11,
                fontWeight: on ? 700 : 500,
                letterSpacing: 0.8,
              }}
            >
              <span style={{ fontSize: 20 }}>{item.icon}</span>
              {item.label}
            </button>
          );
        })}
      </nav>
    </div>
  );
}
