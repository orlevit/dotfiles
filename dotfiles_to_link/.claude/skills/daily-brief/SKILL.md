---
name: daily-brief
description: >-
  Produces a morning briefing from the user's Google Calendar and Gmail: a
  layered summary (TL;DR → details → suggestions) saved as a text file in
  ~/Desktop/summaries, plus inbox triage — drafting replies to mail that needs
  one and starring important mail that doesn't. Use whenever the user asks for
  a daily brief, morning summary, "what's on today", "catch me up on my
  inbox/calendar", "what should I tackle first", or wants their email triaged
  or replies drafted. Invoke with `now` to run once, or `auto` to schedule it
  for 8:00 every morning. Never sends mail — only drafts.
---

# Daily Brief

Give the user a clear picture of their day from their calendar and inbox, do the
boring triage for them, and leave the actual sending to them.

## Two modes

- **`now`** (default if no argument) — run the brief once, right now.
- **`auto`** — set up the recurring 8:00 run, then stop. See [Auto mode](#auto-mode).

If the user just says "daily brief" with no mode, treat it as `now`.

## Before you start

Both Google integrations must be connected. Gmail is usually already
authenticated; Google Calendar often is not. If the calendar tools aren't
available, run the Google Calendar MCP's `authenticate` flow and ask the user to
complete it — don't silently skip the calendar, it's half the brief.

Read the state file `~/Desktop/summaries/.last_run` (ISO timestamp of the
previous run). This is the boundary for "new since last time". If it's missing
(first run), look back exactly 24 hours and no further — don't drown the first
brief in months of backlog. Create `~/Desktop/summaries/` if it doesn't exist.

## Step 1 — Gather

**Calendar:** today's events (and anything tomorrow morning worth a heads-up).
Note times, attendees, locations, and anything that needs prep or travel.

**Mail:** threads that arrived since `.last_run`. A Gmail search like
`after:<unix-timestamp-from-.last_run>` scopes this cleanly. Read enough of each
thread to understand what it's actually asking — subject lines lie.

## Step 2 — Triage the inbox

For each new thread, decide what it needs. You're saving the user clicks, so be
decisive but conservative:

- **Needs a reply** → draft one (Gmail `create_draft` on the thread). Match the
  user's tone, keep it short, answer what was asked. Leave it as a draft —
  **never send.** If a reply needs info you don't have, draft it with a clear
  `[...]` placeholder rather than guessing.
- **Important but no reply needed** (FYI from the boss, a receipt to keep, a
  flight confirmation) → star it (apply the `STARRED` label) so it surfaces later.
- **Neither** (newsletters, noise) → leave it alone. Don't star everything;
  a star that means "everything" means nothing.

Keep a running tally of what you drafted and what you starred — it goes in the brief.

## Step 3 — Write the brief

Save to `~/Desktop/summaries/daily-brief-YYYY-MM-DD.txt` (today's date). If that
file already exists — you've already run today — add the time so you don't
clobber the earlier one: `daily-brief-YYYY-MM-DD-HHMM.txt`. Plain
text, written like a sharp assistant talking to a busy person — short sentences,
no filler, no corporate throat-clearing. Three layers, so the user can stop reading
as soon as they've got what they need:

```
DAILY BRIEF — <Weekday>, <Month DD, YYYY>

=== TL;DR ===
<3-5 bullets. The whole day in ten seconds. First thing to do, the one
thing that could go wrong, anything time-sensitive.>

=== SUMMARY ===
Calendar:
  <events with times; flag conflicts, tight gaps, prep needed>
Inbox (since last brief):
  <what came in that matters; group by sender or topic, not one line per email>
  Drafted replies: <count> — <who/what>
  Starred: <count> — <who/what>

=== SUGGESTIONS ===
Do first:
  <prioritized, with the why — "before the 2pm because they'll ask">
Watch out for:
  <potential problems: double-booking, a deadline buried in an email, a reply
   that's waited too long>
Suggested moves:
  <concrete next steps, including which drafts to review and send>
```

Priorities drive everything: if a 9am meeting needs a doc that an email is still
waiting on, that link is the most important thing in the brief — say so.

After writing, update `~/Desktop/summaries/.last_run` to the current timestamp.

Then tell the user, in one or two lines: where the file is, how many replies you
drafted, how many you starred. Don't paste the whole brief into chat — point them
to the file. (For `auto` runs there's no one watching, so just write the file.)

## Auto mode

When invoked as `auto`, don't run a brief — set up the schedule and stop.

Use the scheduling mechanism (the `schedule` skill / cron tooling) to create a
daily job at **08:00** that runs `daily-brief now`. Cron expression: `0 8 * * *`.
Confirm to the user it's scheduled and how to cancel it. If a daily-brief schedule
already exists, say so instead of creating a duplicate.

## Guardrails

- **Never send email.** Everything is a draft the user reviews. This is the whole
  point — they trust the brief because nothing leaves without them.
- Don't delete, archive, or move mail. Stars and drafts only.
- If calendar or mail is unreachable, write the brief with what you have and say
  plainly at the top what's missing — a partial brief beats none.
