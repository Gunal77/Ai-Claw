---
name: reminders
description: >
  Set, list, edit and delete reminders. Delivers reminder alerts
  via WhatsApp at the scheduled time.
metadata: {"openclaw":{"os":["win32","linux","darwin"]}}
user-invocable: true
---

# Reminders Skill

## Purpose
Create time-based reminders that fire a WhatsApp message to the user.

## Setting a reminder
Trigger phrases:
- "Remind me to [task] at [time]"
- "Remind me in [X] minutes/hours to [task]"
- "Set a reminder for [date] at [time]: [task]"

Steps:
1. Parse the time expression (support IST timezone by default)
2. Extract the task description
3. Schedule using OpenClaw's automation/cron system
4. Confirm: "✅ Reminder set for [day], [time] IST: [task]"

## Listing reminders
Trigger: "What are my reminders?" / "Show my upcoming reminders"
- List all active reminders sorted by time
- Format:
  ```
  ⏰ Your reminders:
  1. [Time] — [Task]
  2. [Time] — [Task]
  ```

## Deleting a reminder
Trigger: "Cancel reminder [number]" / "Delete my [time] reminder"
- Confirm before deleting: "Remove reminder: [task]? (yes/no)"

## At trigger time
When a reminder fires, send this WhatsApp message:
```
⏰ Reminder: [task]
(Set earlier today)
```

## Time parsing rules
- Understand natural language: "tomorrow morning", "in 2 hours",
  "next Monday at 10am", "every weekday at 9am"
- Default timezone: Asia/Kolkata (IST)
- If time is ambiguous (e.g. "at 3" with no AM/PM), ask for clarification
- Recurring reminders: support "every day", "every weekday", "every Monday"
