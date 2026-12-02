# Problem N: <symptom>

Issue: #

- Started: HH:MM
- Finished: HH:MM
- Hints: none / <the hint, and when I took it>
- AI: not used / used from HH:MM for …

<!-- Guidance is in comments like this one; it does not render, so it can stay.
     Every claim points to a command and its output. -->

## Symptom

<!-- The command I ran and its output or error, exactly as I saw it. -->

```
$ <command>
<output>
```

## Investigation

<!-- One row per check. The first hypothesis is written before anything else, without AI.
     A new hypothesis starts a new row. -->

| Hypothesis | Check (command) | Result | So |
|---|---|---|---|
|  |  |  |  |

## Cause

- Layer:
- Place: <!-- the file and line, or the component -->
- What was wrong:

## Fix

<!-- What changed, and proof that the original symptom is gone:
     the command from Symptom run again, and its output now. -->

## Catching it next time

<!-- What would catch this failure before anyone sees the symptom?
     The check script in this pull request, with its result with and without the patch,
     or, if no short script fits, the existing signal that shows it and the command that reads it. -->

## What would have found it faster

<!-- Looking back at my own investigation: which check should have come first, and what clue pointed to it? -->
