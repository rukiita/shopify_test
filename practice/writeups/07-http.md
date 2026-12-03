# Problem 7: A signed webhook gets 401 over HTTPS but 200 over HTTP

Issue: #146

- Started: 16:53
- Finished: HH:MM
- Hints: none / <the hint, and when I took it>
- AI: not used / used from HH:MM for …

<!-- Guidance is in comments like this one; it does not render, so it can stay.
     Every claim points to a command and its output. -->

## Symptom

<!-- The command I ran and its output or error, exactly as I saw it. -->

```
docker compose -f practice/compose.yaml logs app
app-1  | [shopify-api/INFO] version 15.0.1, environment React Router
app-1  | [react-router-serve] http://localhost:3000 (http://0.0.0.0:3000)
app-1  | [webhook] received order 1001
app-1  | POST /webhooks/orders 401 - - 17.594 ms
app-1  | SyntaxError: Unexpected end of JSON input
app-1  |     at JSON.parse (<anonymous>)
app-1  |     at parseJSONFromBytes (node:internal/deps/undici/undici:4432:19)
app-1  |     at successSteps (node:internal/deps/undici/undici:7087:27)
app-1  |     at readAllBytes (node:internal/deps/undici/undici:6004:13)
app-1  |     at processTicksAndRejections (node:internal/process/task_queues:104:5)
app-1  | POST /webhooks/orders 500 - - 14.241 ms
app-1  | [webhook] received order 1001
app-1  | POST /webhooks/orders 401 - - 2.443 ms
app-1  | SyntaxError: Unexpected end of JSON input
app-1  |     at JSON.parse (<anonymous>)
app-1  |     at parseJSONFromBytes (node:internal/deps/undici/undici:4432:19)
app-1  |     at successSteps (node:internal/deps/undici/undici:7087:27)
app-1  |     at readAllBytes (node:internal/deps/undici/undici:6004:13)
app-1  |     at processTicksAndRejections (node:internal/process/task_queues:104:5)
app-1  | POST /webhooks/orders 500 - - 5.147 ms
```

## Investigation

<!-- One row per check. The first hypothesis is written before anything else, without AI.
     A new hypothesis starts a new row. -->

| Hypothesis | Check (command) | Result | So |
|---|---|---|---|
|app's parse error|docker compose -f practice/compose.yaml logs app|Symptom|app's code|
|app's process is no problem|check webhook.orders.ts|the process is correct|a webhook request or nginx proxy setting is wrong|
|nginx proxy setting is wrong|check default.conf| proxy_pass_request_body off;proxy_set_header Content-Length "";|delete this setting|

## Cause

- Layer:nginx proxy setting
- Place: default.conf
- What was wrong:
  proxy settings delete request body and header.

## Fix

<!-- What changed, and proof that the original symptom is gone:
     the command from Symptom run again, and its output now. -->

delete

```nginx
proxy_pass_request_body off;
proxy_set_header Content-Length "";
```

## Catching it next time

<!-- What would catch this failure before anyone sees the symptom?
     The check script in this pull request, with its result with and without the patch,
     or, if no short script fits, the existing signal that shows it and the command that reads it. -->

this time, the app's code is simple, so it's easy to assume that the root cause comes from nginx. but if the app's code were complicated, it'll be difficult.

## What would have found it faster

<!-- Looking back at my own investigation: which check should have come first, and what clue pointed to it? -->

The issue already told me to send over both ports, and that comparison was what pointed at nginx. In a real incident nobody hands me that. Next time, I should set up the comparison myself first: the same request through another entrance, or straight to the app without the proxy.
