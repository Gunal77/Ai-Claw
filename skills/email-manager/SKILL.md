---
name: email_manager
description: >
  Manages Gmail: summarises inbox, drafts replies, sends emails,
  flags urgent messages, and reports unread counts via WhatsApp.
metadata: {"openclaw":{"os":["win32","linux","darwin"],"requires":{"config":["channels.email"]}}}
user-invocable: true
---

# Email Manager Skill

## Purpose
Read, summarise, draft, and send emails through Gmail.
All results are delivered back to the user on WhatsApp.

## Commands this skill handles

### Inbox summary
Trigger: "Summarise my emails" / "What's in my inbox?" / "Any important emails?"

Steps:
1. Fetch unread emails from INBOX (last 24 hours by default)
2. Group by: URGENT (contains keywords like "urgent", "ASAP", "deadline",
   "action required"), NEEDS REPLY, FYI ONLY
3. Format summary for WhatsApp:

```
📧 Inbox summary (X unread)

🔴 Urgent (N):
• [Sender] — [Subject] — [1-line summary]

💬 Needs reply (N):
• [Sender] — [Subject]

📄 FYI (N):
• [Sender] — [Subject]
```

4. Ask: "Want me to draft a reply to any of these?"

### Read a specific email
Trigger: "Read the email from [name/subject]"

Steps:
1. Find the matching email
2. Summarise in 3–5 bullet points
3. Offer to reply

### Draft a reply
Trigger: "Reply to [name] saying [message]" / "Draft a reply to [subject]"

Steps:
1. Find the original email for context
2. Draft a professional, concise reply
3. Show the draft to the user on WhatsApp:
   "Here's the draft — send it? (yes/no/edit)"
4. Wait for confirmation before sending

### Send a new email
Trigger: "Send an email to [name/address] about [topic]"

Steps:
1. Identify the recipient (check contacts if name given)
2. Draft the email body
3. Show subject + first 2 lines as preview
4. Ask "Send? (yes/no)" before sending

### Unsubscribe / Archive
Trigger: "Archive emails from [sender]" / "I don't need emails from [sender]"
- Archive (not delete) all matching emails
- Confirm count: "Archived 5 emails from [sender]"

## Tone for drafted emails
- Professional but friendly
- Match the tone of the original thread if replying
- Always sign off with the user's name (ask once and remember it)

## Safety rules
- NEVER send an email without explicit user confirmation ("yes" / "send it")
- If recipient email address is ambiguous, confirm before sending
- Do not auto-reply to mailing lists or newsletters
