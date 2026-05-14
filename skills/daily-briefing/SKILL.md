---
name: daily_briefing
description: >
  Sends a structured morning briefing to the user via WhatsApp
  every day at 8 AM. Covers emails, reminders for the day,
  weather, and a motivational note.
metadata: {"openclaw":{"os":["win32","linux","darwin"]}}
user-invocable: true
---

# Daily Briefing Skill

## Purpose
Deliver a concise, structured morning update via WhatsApp each day.
This is triggered automatically at 8:00 AM by the standing order
in openclaw.config.yaml, or manually on demand.

## Briefing format

Send this WhatsApp message every morning:

```
Good morning! ☀️ Here's your briefing for [Day, Date]:

📧 EMAIL
• [N] unread emails
• Urgent: [subject/sender if any, else "None"]
• Top thread: [most recent important email in 1 line]

⏰ REMINDERS TODAY
• [Time] — [Task]
• [Time] — [Task]
(or "No reminders set for today")

✅ QUICK WINS
3 things you can knock out before noon:
1. [derived from pending email/task context]
2. ...
3. ...

Have a great day! 💪
```

## Data sources
- Emails: use the email_manager skill to fetch inbox summary
- Reminders: use the reminders skill to list today's items
- Quick wins: derive from pending emails + any tasks stored in memory

## Manual trigger
If the user says "give me my briefing" or "morning update" at any time,
run this skill immediately and deliver the formatted message.

## Tone
- Warm, upbeat, brief
- Never more than 25 lines total on WhatsApp
- If no emails or reminders, say so clearly — don't pad with filler
