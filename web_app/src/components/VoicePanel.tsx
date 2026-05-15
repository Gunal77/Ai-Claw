"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { sendOpenClawMessage } from "@/lib/openclaw";
import { loadOpenClawSettings } from "@/lib/settings";

type VoiceState = "idle" | "listening" | "thinking" | "speaking";

type Msg = { role: "user" | "assistant" | "error"; text: string };

function getRecognition(): SpeechRecognition | null {
  if (typeof window === "undefined") return null;
  const C = window.SpeechRecognition ?? window.webkitSpeechRecognition;
  if (!C) return null;
  return new C();
}

function speak(text: string, onEnd: () => void): void {
  window.speechSynthesis.cancel();
  const u = new SpeechSynthesisUtterance(text);
  u.lang = "en-IN";
  u.rate = 0.92;
  u.pitch = 1;
  u.onend = onEnd;
  u.onerror = onEnd;
  window.speechSynthesis.speak(u);
}

export function VoicePanel() {
  const [state, setState] = useState<VoiceState>("idle");
  const [transcript, setTranscript] = useState("");
  const [status, setStatus] = useState("Tap the mic and speak");
  const [messages, setMessages] = useState<Msg[]>([]);
  const [typed, setTyped] = useState("");
  const [sttOk, setSttOk] = useState(false);
  const recRef = useRef<SpeechRecognition | null>(null);
  const finalRef = useRef("");
  const heardRef = useRef("");

  useEffect(() => {
    setSttOk(!!getRecognition());
  }, []);

  const scrollRef = useRef<HTMLDivElement>(null);
  useEffect(() => {
    scrollRef.current?.scrollTo({ top: scrollRef.current.scrollHeight, behavior: "smooth" });
  }, [messages]);

  const sendToOpenClaw = useCallback(async (text: string) => {
    const t = text.trim();
    if (!t) return;
    setState("thinking");
    setStatus("Thinking…");
    setMessages((m) => [...m, { role: "user", text: t }]);
    setTranscript("");
    setTyped("");

    try {
      const reply = await sendOpenClawMessage(t, loadOpenClawSettings());
      setMessages((m) => [...m, { role: "assistant", text: reply }]);
      setState("speaking");
      setStatus("Speaking…");
      speak(reply, () => {
        setState("idle");
        setStatus("Tap the mic and speak");
      });
    } catch (e) {
      const err = String(e);
      setMessages((m) => [...m, { role: "error", text: `Could not reach OpenClaw: ${err}` }]);
      setState("idle");
      setStatus(`Error: ${err}`);
    }
  }, []);

  const stopListening = useCallback(() => {
    try {
      recRef.current?.stop();
    } catch {
      /* ignore */
    }
    recRef.current = null;
    setState("idle");
    setStatus("Tap the mic and speak");
  }, []);

  const startListening = useCallback(() => {
    const rec = getRecognition();
    if (!rec) {
      setStatus("Speech recognition not available (use Chrome over HTTPS or localhost).");
      return;
    }
    finalRef.current = "";
    heardRef.current = "";
    setTranscript("");
    setState("listening");
    setStatus("Listening…");
    rec.continuous = false;
    rec.interimResults = true;
    rec.lang = "en-IN";

    rec.onresult = (ev) => {
      let interim = "";
      let fin = "";
      for (let i = ev.resultIndex; i < ev.results.length; i++) {
        const r = ev.results[i];
        if (r.isFinal) fin += r[0]?.transcript ?? "";
        else interim += r[0]?.transcript ?? "";
      }
      if (fin) finalRef.current = (finalRef.current + fin).trim();
      const combined = (finalRef.current + interim).trim();
      heardRef.current = combined;
      setTranscript(combined);
    };

    rec.onerror = (ev) => {
      const code = ev.error;
      const soft = code === "no-speech" || code === "aborted" || code === "audio-capture";
      recRef.current = null;
      setState("idle");
      if (soft) {
        setStatus(
          code === "no-speech"
            ? "No speech detected—try again or check the microphone permission."
            : "Could not capture audio—check mic permission."
        );
      } else {
        setStatus(`Voice: ${code}`);
      }
    };

    rec.onend = () => {
      recRef.current = null;
      const text = (finalRef.current.trim() || heardRef.current.trim());
      if (text) {
        void sendToOpenClaw(text);
      } else {
        setState("idle");
        setStatus("Tap the mic and speak");
      }
    };

    recRef.current = rec;
    try {
      rec.start();
    } catch {
      setState("idle");
      setStatus("Could not start listening—try again.");
    }
  }, [sendToOpenClaw]);

  const toggleMic = () => {
    if (state === "listening") {
      stopListening();
      return;
    }
    if (state === "thinking" || state === "speaking") return;
    startListening();
  };

  const statusDot =
    state === "idle"
      ? "#374151"
      : state === "listening"
        ? "#ff5a36"
        : state === "thinking"
          ? "#fbbf24"
          : "#1ecfb0";

  return (
    <div style={{ display: "flex", flexDirection: "column", height: "100%", minHeight: 0 }}>
      <header
        style={{
          display: "flex",
          alignItems: "center",
          justifyContent: "space-between",
          padding: "12px 16px",
          borderBottom: "1px solid var(--border)",
          flexShrink: 0,
        }}
      >
        <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
          <span style={{ fontSize: 20 }}>🦞</span>
          <span style={{ fontWeight: 600, fontSize: 17 }}>AI CLAW</span>
          <span
            style={{
              width: 8,
              height: 8,
              borderRadius: "50%",
              background: statusDot,
            }}
          />
        </div>
        <button
          type="button"
          onClick={() => setMessages([])}
          title="Clear chat"
          style={{
            background: "transparent",
            border: "none",
            color: "var(--text-primary)",
            cursor: "pointer",
            fontSize: 18,
          }}
        >
          🗑
        </button>
      </header>

      <div ref={scrollRef} style={{ flex: 1, overflow: "auto", padding: "12px 16px" }}>
        {messages.length === 0 ? (
          <div style={{ textAlign: "center", padding: "48px 16px", color: "var(--text-muted)" }}>
            <div style={{ fontSize: 56, marginBottom: 16 }}>🦞</div>
            <div style={{ color: "var(--text-primary)", fontWeight: 600, fontSize: 18, marginBottom: 8 }}>
              Your AI Claw Assistant
            </div>
            <div style={{ fontSize: 14, marginBottom: 32 }}>{status}</div>
            <div style={{ display: "flex", flexDirection: "column", gap: 8, alignItems: "center" }}>
              {['"Summarise my emails"', '"Remind me at 6pm to call doctor"', '"Morning briefing"'].map(
                (h) => (
                  <span
                    key={h}
                    style={{
                      padding: "8px 14px",
                      borderRadius: 20,
                      border: "1px solid var(--border)",
                      background: "var(--bg-card)",
                      fontSize: 13,
                      color: "#9ca3af",
                    }}
                  >
                    {h}
                  </span>
                )
              )}
            </div>
          </div>
        ) : (
          messages.map((m, i) => <ChatBubble key={i} role={m.role} text={m.text} />)
        )}
      </div>

      {state === "listening" && transcript && (
        <div
          style={{
            margin: "4px 16px",
            padding: "10px 14px",
            borderRadius: 12,
            background: "#1f2937",
            border: "1px solid rgba(255,90,54,0.35)",
            color: "#d1d5db",
            fontSize: 14,
          }}
        >
          {transcript}
        </div>
      )}

      {state === "listening" && (
        <div style={{ display: "flex", justifyContent: "center", gap: 4, padding: "8px 0" }}>
          {[0, 1, 2, 3, 4].map((i) => (
            <div key={i} className="wave-bar" style={{ animationDelay: `${i * 0.08}s` }} />
          ))}
        </div>
      )}

      <div style={{ textAlign: "center", fontSize: 12, color: "var(--text-muted)", paddingBottom: 4 }}>
        {status}
        {!sttOk && (
          <div style={{ marginTop: 6, fontSize: 11 }}>
            Or type below and press Send (works without speech API).
          </div>
        )}
      </div>

      <div style={{ padding: "0 16px 12px", display: "flex", gap: 8 }}>
        <input
          type="text"
          value={typed}
          onChange={(e) => setTyped(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === "Enter" && typed.trim()) void sendToOpenClaw(typed);
          }}
          placeholder="Type a message…"
          disabled={state === "thinking" || state === "speaking"}
          style={{
            flex: 1,
            padding: "10px 12px",
            borderRadius: 10,
            border: "1px solid var(--border)",
            background: "var(--bg-card)",
            color: "var(--text-primary)",
            fontFamily: "inherit",
          }}
        />
        <button
          type="button"
          disabled={!typed.trim() || state === "thinking" || state === "speaking"}
          onClick={() => void sendToOpenClaw(typed)}
          style={{
            padding: "0 16px",
            borderRadius: 10,
            border: "none",
            background: "#ff5a36",
            color: "#fff",
            fontWeight: 700,
            cursor: "pointer",
            fontFamily: "inherit",
          }}
        >
          Send
        </button>
      </div>

      <div style={{ display: "flex", justifyContent: "center", paddingBottom: 36 }}>
        <button
          type="button"
          onClick={toggleMic}
          disabled={state === "thinking" || state === "speaking"}
          className={state === "listening" ? "mic-pulse" : undefined}
          style={{
            width: 80,
            height: 80,
            borderRadius: "50%",
            border: `2px solid ${state === "listening" ? "#ff5a36" : "#374151"}`,
            background:
              state === "listening"
                ? "#ff5a36"
                : state === "thinking" || state === "speaking"
                  ? "#1f2937"
                  : "#1a2235",
            color: state === "thinking" || state === "speaking" ? "#4b5563" : "#fff",
            cursor: state === "thinking" || state === "speaking" ? "not-allowed" : "pointer",
            fontSize: 28,
            boxShadow:
              state === "listening" ? "0 0 24px 4px rgba(255,90,54,0.35)" : "none",
          }}
        >
          {state === "listening" ? "■" : "🎤"}
        </button>
      </div>
    </div>
  );
}

function ChatBubble({ role, text }: { role: Msg["role"]; text: string }) {
  const isUser = role === "user";
  const isError = role === "error";
  const bg = isError ? "var(--error-bg)" : isUser ? "rgba(255,90,54,0.12)" : "#1f2937";
  const border = isError ? "var(--error-border)" : isUser ? "rgba(255,90,54,0.3)" : "#374151";
  const color = isError ? "var(--error-text)" : "var(--text-primary)";

  return (
    <div
      style={{
        display: "flex",
        justifyContent: isUser ? "flex-end" : "flex-start",
        marginBottom: 12,
      }}
    >
      <div
        style={{
          maxWidth: "82%",
          padding: "10px 14px",
          borderRadius: isUser ? "16px 16px 4px 16px" : "16px 16px 16px 4px",
          background: bg,
          border: `1px solid ${border}`,
          color,
          fontSize: 14,
          lineHeight: 1.55,
          whiteSpace: "pre-wrap",
        }}
      >
        {!isUser && (
          <div
            style={{
              fontSize: 10,
              fontWeight: 700,
              letterSpacing: 1.2,
              color: "#ff5a36",
              marginBottom: 4,
            }}
          >
            {isError ? "⚠ ERROR" : "🦞 ASSISTANT"}
          </div>
        )}
        {text}
      </div>
    </div>
  );
}
