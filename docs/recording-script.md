# Video scripts

Every deliverable tells the story of a park that loses its guests' time and can now act earlier. Say the answer before showing the code.

## Script card

Write one after each ticket, in your own words. About 60 words take 25 to 30 seconds.

```
Ticket:
Why the business cares (say this first):
I say (2 or 3 sentences):
I show (screen, cell or panel):
I run (command or cell):
Expected result:
Seconds:
If it fails, I show:
```

Start from the business, not from the tool:

| Ticket | Instead of | Start with |
| --- | --- | --- |
| A1 | "NiFi calls the API every minute" | "The manager sees the park as it is now, not an hour ago" |
| B3 | "We use a five-minute window" | "One slow minute should not trigger a false alarm" |
| C2 | "We compute the 90th percentile" | "Forty minutes can be normal for one ride and serious for another" |
| C4 | "We train a regression" | "Thirty minutes is enough time to move people" |
| D1 | "We build a graph with GraphFrames" | "Managers think in zones of the park, not in lists of rides" |
| D2 | "We join downtime with neighbours" | "It shows where to send staff when a ride stops" |
| E3 | "We compare the outputs" | "The manager can trust the numbers" |

## Individual video (R3)

9 minutes 45 seconds; the brief allows 10. All blocks except 5 cover the same content for everyone, each in their own words. Block 5 uses your best four or five script cards.

| # | Time | Block | What to say and show | Write it |
| --- | --- | --- | --- | --- |
| 1 | 0:00–1:15 | The business problem | One family stuck in a queue. Who loses time, who can act, our three questions, my role | 27 Dec, after R0 |
| 2 | 1:15–2:45 | The answer first | The dashboard, and what a manager decides with each panel | 8 Jan, after D4 |
| 3 | 2:45–3:45 | How it works | Follow one message from the park to that decision | 30 Dec, after G2 |
| 4 | 3:45–4:30 | Start it up | Start services, create tables, check the data | 4 Jan, after S4 |
| 5 | 4:30–6:45 | My part in depth | My code, one decision I made, and what it changes for the manager | After each ticket, final by 8 Jan |
| 6 | 6:45–8:30 | One day in the park | Replay the day as the manager lives it: alert, decision, result | 11 Jan, after E3 |
| 7 | 8:30–9:00 | Can we trust it? | My numbers match the expected results | 12 Jan, after E4 |
| 8 | 9:00–9:45 | Value and next step | What the park gains, one limit, and phase 2 for guests | 12 Jan |

### Before recording

- [ ] I read the script aloud with a timer and it takes less than 9:45
- [ ] The result tables are empty and the checkpoint is new
- [ ] I know which cells are slow, and where to pause the recording
- [ ] Notifications are off and the text on screen is large
- [ ] Camera on, microphone tested, output in MP4 or MOV
- [ ] The words are mine. The brief penalises using AI as a team member

## Team video (R2)

8 minutes 45 seconds, all five on camera, no code. It opens with the 3D film of the park (V1).

| Block | Time | Presented by | Message |
| --- | --- | --- | --- |
| The business problem, told over the 3D film | 1:00 | Platform | One family's bad day: who loses time, who can act, our three questions |
| The answer first | 1:45 | Dashboard and story | The dashboard, and the decision behind each panel |
| Where and when the park congests | 1:15 | Streaming | What a manager would do at that moment |
| What happens when a ride stops | 1:15 | Data | Where guests go, and which rides need help |
| Thirty minutes ahead | 1:15 | Forecast | How much earlier the manager can act, and how often we are wrong |
| How it works, in one picture | 0:45 | Platform | One slide, no code |
| Value, limits and phase 2 | 1:00 | Dashboard and story | What the park gains, and the nearby ride offered to guests |
