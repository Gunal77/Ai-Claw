import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "AI Claw Assistant",
  description: "Voice + OpenClaw — web companion to ai-claw",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body style={{ margin: 0 }}>{children}</body>
    </html>
  );
}
