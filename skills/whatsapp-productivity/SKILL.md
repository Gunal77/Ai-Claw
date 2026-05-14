---
name: whatsapp_productivity
description: >
  Handles productivity commands arriving via WhatsApp.
  Responds to natural language requests for tasks, reminders,
  summaries, and quick questions sent from the user's Android phone.
metadata: {"openclaw":{"os":["win32","linux","darwin"]}}
user-invocable: true
---

# WhatsApp Productivity Skill

## Purpose
This skill handles all messages that arrive via the WhatsApp channel
from the user's Android device. It acts as a personal productivity
assistant that understands plain conversational language.

## Trigger phrases (examples)
The agent should activate this skill when the user sends messages like:
- "What's on my calendar today?"
- "Remind me to [task] at [time]"
- "What are my pending tasks?"
- "Send a message to [contact] saying [message]"
- "Add [item] to my to-do list"
- "Quick note: [note content]"

## Behaviour

### Responding via WhatsApp
- Keep replies **short and scannable** — this is a phone screen
- Use plain text, avoid markdown formatting in replies
- If a task will take time, send a brief acknowledgement first:
  e.g. "Got it, checking your inbox now…"

### Task understanding
When the user sends a task request:
1. Parse the intent (remind, summarise, search, note, send)
2. Extract entities (time, person, topic)
3. Execute the appropriate tool or skill
4. Confirm completion in 1–2 sentences

### Reminders
- Store reminders with the `reminders` skill
- Always confirm: "Reminder set for [time]: [task]"
- At the trigger time, send a WhatsApp message to the user

### Quick questions
- Use web search for factual/current questions
- Keep answers to 2–3 sentences max on WhatsApp

### Voice messages
If the user sends a voice note:
1. Transcribe it using the built-in transcription tool
2. Treat the transcription as a normal text command
3. Confirm what you understood before acting

## Error handling
- If a request is ambiguous, ask one short clarifying question
- If a tool fails, tell the user simply: "Couldn't do that — [one-line reason]"
- Never send raw error stack traces to WhatsApp
