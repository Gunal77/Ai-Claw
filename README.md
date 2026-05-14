# ai-claw — Personal Productivity Assistant

A personal AI assistant built on **OpenClaw** that you control from your
Android phone via **WhatsApp** and **Email**.

---

## What it does

| You say on WhatsApp | What happens |
|---|---|
| "Summarise my emails" | Reads Gmail, sends a grouped summary back |
| "Reply to Rahul saying I'll call at 5" | Drafts + sends after your confirmation |
| "Remind me to take medicine at 9pm" | Sets a reminder, pings you at 9 PM |
| "What's on my calendar today?" | Reads Google Calendar, replies |
| "Morning briefing" | Sends email + reminders + 3 quick wins |

---

## Project structure

```
ai-claw/
├── openclaw.config.yaml          # Main config (model, channels, skills, automations)
├── .env.example                  # Env var template — copy to .env and fill in
├── README.md                     # This file
└── skills/
    ├── whatsapp-productivity/    # Handles WhatsApp commands
    │   └── SKILL.md
    ├── email-manager/            # Gmail: read, draft, send
    │   └── SKILL.md
    ├── reminders/                # Set & fire time-based reminders
    │   └── SKILL.md
    └── daily-briefing/           # Automated 8 AM WhatsApp briefing
        └── SKILL.md
```

---

## Setup (step by step)

### 1. Prerequisites
```bash
node --version   # Must be v22 or higher
npm install -g openclaw@latest
openclaw --version
```

### 2. Configure environment
```bash
# In this folder:
copy .env.example .env
# Open .env and fill in your ANTHROPIC_API_KEY and Gmail credentials
```

### 3. Edit config
Open `openclaw.config.yaml` and replace:
- `+91XXXXXXXXXX` with your actual WhatsApp number

### 4. Run onboarding
```bash
openclaw onboard --install-daemon
```
When prompted, point it to this project folder as the workspace.

### 5. Connect WhatsApp
```bash
openclaw channels setup whatsapp
```
A QR code appears — scan it with WhatsApp on your Android
(WhatsApp → Linked Devices → Link a device).

### 6. Load skills
```bash
openclaw skills list     # should show: whatsapp_productivity, email_manager, reminders, daily_briefing
```

### 7. Test it
Send a WhatsApp message to your own number:
```
Morning briefing
```
You should receive the formatted daily briefing back.

---

## Useful commands

```bash
openclaw status                  # Is the gateway running?
openclaw doctor                  # Check for misconfigurations
openclaw logs --follow           # Live activity log
openclaw skills list             # Confirm skills are loaded
openclaw channels status --probe # Check WhatsApp + Email connectivity
```

---

## Automations (scheduled)

Defined in `openclaw.config.yaml`:

| Time | Action |
|---|---|
| 8:00 AM daily | Morning briefing sent to WhatsApp |
| 6:00 PM daily | Unread email summary sent to WhatsApp |

Timezone is set to `Asia/Kolkata` (IST) in `.env`.

---

## Security notes

- Add only your own number to `allowFrom` in the config
- Never commit `.env` to git (it's gitignored)
- Skills use `exec` sparingly — review any community skills before installing
- Keep `openclaw doctor` clean before going live
