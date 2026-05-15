"use client";

const section = (t: string) => (
  <div style={{ color: "#ff5a36", fontSize: 11, fontWeight: 700, letterSpacing: 1.6, marginBottom: 12 }}>
    {t}
  </div>
);

function Node({
  emoji,
  label,
  sub,
  color,
  wide,
}: {
  emoji: string;
  label: string;
  sub: string;
  color: string;
  wide?: boolean;
}) {
  return (
    <div
      style={{
        width: wide ? "100%" : undefined,
        padding: "12px 14px",
        borderRadius: 12,
        background: `${color}14`,
        border: `1px solid ${color}59`,
        display: "flex",
        alignItems: "center",
        gap: 10,
      }}
    >
      <span style={{ fontSize: 22 }}>{emoji}</span>
      <div>
        <div style={{ color: "var(--text-primary)", fontSize: 13, fontWeight: 600 }}>{label}</div>
        <div style={{ color: "var(--text-muted)", fontSize: 11 }}>{sub}</div>
      </div>
    </div>
  );
}

function Arrow() {
  return (
    <div style={{ display: "flex", flexDirection: "column", alignItems: "center", padding: "8px 0" }}>
      <div style={{ width: 1.5, height: 16, background: "#374151" }} />
      <span style={{ color: "#374151", fontSize: 18, lineHeight: 0 }}>▼</span>
    </div>
  );
}

export function ChartPanel() {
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
        ASSISTANT ARCHITECTURE
      </header>

      {section("HOW IT WORKS")}
      <div
        style={{
          background: "var(--bg-card)",
          borderRadius: 16,
          border: "1px solid var(--border)",
          padding: 20,
          marginBottom: 32,
        }}
      >
        <Node emoji="📱" label="YOU (Web / Android)" sub="Voice · WhatsApp · Text" color="#1ecfb0" wide />
        <Arrow />
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 12 }}>
          <Node emoji="💬" label="WhatsApp" sub="wacli QR scan" color="#25d366" />
          <Node emoji="📧" label="Gmail" sub="Read · Send · Draft" color="#4285f4" />
        </div>
        <Arrow />
        <Node emoji="🦞" label="OpenClaw Gateway" sub="Your PC, LAN, or hosted URL" color="#ff5a36" wide />
        <Arrow />
        <Node emoji="🤖" label="Claude AI (Anthropic)" sub="claude-sonnet · Reasoning" color="#7c3aed" wide />
        <Arrow />
        <div style={{ display: "grid", gridTemplateColumns: "repeat(4, 1fr)", gap: 8 }}>
          {[
            ["📧", "Email"],
            ["📅", "Calendar"],
            ["⏰", "Reminders"],
            ["🔍", "Search"],
          ].map(([e, l]) => (
            <div
              key={l}
              style={{
                textAlign: "center",
                padding: "10px 4px",
                borderRadius: 10,
                border: "1px solid #374151",
                background: "#1f2937",
              }}
            >
              <div style={{ fontSize: 18 }}>{e}</div>
              <div style={{ color: "#9ca3af", fontSize: 10 }}>{l}</div>
            </div>
          ))}
        </div>
      </div>

      {section("SKILLS INSTALLED")}
      <div
        style={{
          display: "grid",
          gridTemplateColumns: "repeat(auto-fill, minmax(160px, 1fr))",
          gap: 12,
          marginBottom: 32,
        }}
      >
        {[
          { e: "💬", n: "WhatsApp Productivity", d: "Handles all WA commands", c: "#25d366" },
          { e: "📧", n: "Email Manager", d: "Read · draft · send Gmail", c: "#4285f4" },
          { e: "⏰", n: "Reminders", d: "Time-based alerts via WA", c: "#fbbf24" },
          { e: "🌅", n: "Daily Briefing", d: "8 AM automated summary", c: "#ff5a36" },
        ].map((s) => (
          <div
            key={s.n}
            style={{
              padding: 14,
              borderRadius: 14,
              border: `1px solid ${s.c}4d`,
              background: `${s.c}12`,
            }}
          >
            <div style={{ fontSize: 24 }}>{s.e}</div>
            <div style={{ fontWeight: 600, fontSize: 12, color: "var(--text-primary)", marginTop: 6 }}>{s.n}</div>
            <div style={{ fontSize: 10, color: "var(--text-muted)", marginTop: 4 }}>{s.d}</div>
          </div>
        ))}
      </div>

      {section("AUTOMATIONS")}
      {[
        { time: "8:00 AM", icon: "🌅", label: "Morning briefing", desc: "Emails + reminders + 3 quick wins" },
        { time: "6:00 PM", icon: "📧", label: "Email summary", desc: "Unread emails from today" },
        { time: "On demand", icon: "🎙️", label: "Voice command", desc: "Speak → OpenClaw → spoken reply" },
        { time: "Always", icon: "💬", label: "WhatsApp listener", desc: "Responds to your WA messages 24/7" },
      ].map((a) => (
        <div
          key={a.label}
          style={{
            display: "flex",
            alignItems: "center",
            gap: 12,
            padding: 14,
            marginBottom: 10,
            borderRadius: 12,
            border: "1px solid var(--border)",
            background: "var(--bg-card)",
          }}
        >
          <span style={{ fontSize: 22 }}>{a.icon}</span>
          <div style={{ flex: 1 }}>
            <div style={{ fontWeight: 600, fontSize: 13 }}>{a.label}</div>
            <div style={{ fontSize: 11, color: "var(--text-muted)" }}>{a.desc}</div>
          </div>
          <span
            style={{
              fontSize: 10,
              fontWeight: 700,
              color: "#ff5a36",
              padding: "4px 8px",
              borderRadius: 6,
              border: "1px solid rgba(255,90,54,0.3)",
              background: "rgba(255,90,54,0.12)",
            }}
          >
            {a.time}
          </span>
        </div>
      ))}
    </div>
  );
}
