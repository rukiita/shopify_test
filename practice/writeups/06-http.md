# Problem 6: Every signed webhook is rejected with 401

Issue: #145

- Started: 15:20
- Finished: HH:MM
- Hints: none / <the hint, and when I took it>
- AI: not used / used from HH:MM for …

<!-- Guidance is in comments like this one; it does not render, so it can stay.
     Every claim points to a command and its output. -->

## Symptom

<!-- The command I ran and its output or error, exactly as I saw it. -->

```
$ VERBOSE=1 practice/scripts/send-webhook.sh
< HTTP/1.1 401 Unauthorized
< Server: nginx/1.27.5
< Date: Thu, 03 Dec 2026 06:18:18 GMT
< Transfer-Encoding: chunked
< Connection: keep-alive
<
* Connection #0 to host localhost left intact
```

## Investigation

<!-- One row per check. The first hypothesis is written before anything else, without AI.
     A new hypothesis starts a new row. -->

| Hypothesis | Check (command) | Result | So |
|---|---|---|---|
|verification violation|VERBOSE=1 practice/scripts/send-webhook.sh|< HTTP/1.1 401 Unauthorized|check nginx|
|app return 401 because nginx is just a proxy which doesnt have verification flow|docker compose -f practice/compose.yaml logs nginx|192.168.65.1 - - [03/Dec/2026:06:18:18 +0000] "POST /webhooks/orders HTTP/1.1" 401 5 "-" "curl/8.7.1" "-"|check app logs|
|app's verification process is wrong|docker compose -f practice/compose.yaml logs app|app-1 \| [webhook] received order 1001<br>app-1 、POST /webhooks/orders 401 - - 17.594 ms|check the raw request body without changing|

## Cause

- Layer:application
- Place: app process
- What was wrong:
  A request was tampered with new body or header

## Fix

<!-- What changed, and proof that the original symptom is gone:
     the command from Symptom run again, and its output now. -->

delete the subsequent process.

```ts
const headers = new Headers(incoming.headers);
headers.delete("content-length");
const request = new Request(incoming.url, {
method: incoming.method,
headers,
body: JSON.stringify(order, null, 2),
});
```

## Catching it next time

<!-- What would catch this failure before anyone sees the symptom?
     The check script in this pull request, with its result with and without the patch,
     or, if no short script fits, the existing signal that shows it and the command that reads it. -->

check the raw data,after that,change it if it's neccesary.

## What would have found it faster

<!-- Looking back at my own investigation: which check should have come first, and what clue pointed to it? -->
