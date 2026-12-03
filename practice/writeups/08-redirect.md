# Problem 8: Over HTTPS, the redirects never end

Issue: #149

- Started:18:18
- Finished: HH:MM
- Hints: none / <the hint, and when I took it>
- AI: not used / used from HH:MM for …

<!-- Guidance is in comments like this one; it does not render, so it can stay.
     Every claim points to a command and its output. -->

## Symptom

<!-- The command I ran and its output or error, exactly as I saw it. -->

```
VERBOSE=1 practice/scripts/send-webhook.sh
* upload completely sent off: 140 bytes
< HTTP/1.1 308 Permanent Redirect
< Server: nginx/1.27.5
< Date: Thu, 03 Dec 2026 11:47:25 GMT
< Transfer-Encoding: chunked
< Connection: keep-alive
< location: https://localhost:8443/webhooks/orders
<
* Connection #0 to host localhost left intact
```

```
::packet length too long error:0A000139:SSL routines::record layer failure) while SSL handshaking to upstream, client: 192.168.65.1, server: localhost, request: "POST /webhooks/orders HTTP/1.1", upstream: "https://172.21.0.2:3000/webhooks/orders", host: "localhost:8443"
nginx-1  | 192.168.65.1 - - [03/Dec/2026:11:50:44 +0000] "POST /webhooks/orders HTTP/1.1" 502 157 "-" "curl/8.7.1" "-"
```

## Investigation

<!-- One row per check. The first hypothesis is written before anything else, without AI.
     A new hypothesis starts a new row. -->

| Hypothesis | Check (command) | Result | So |
|---|---|---|---|
|request body or proxy setting or app's process is something wrong|VERBOSE=1 practice/scripts/send-webhook.sh|HTTP/1.1 308 Permanent Redirect|check proxy setting,change http to https|
|502|docker compose -f practice/compose.yaml logs nginx|SSL_do_handshake() failed|fix https|
|proxy setting?|VERBOSE=1 practice/scripts/send-webhook.sh|HTTP/1.1 308 Permanent Redirect|check proxy setting|

## Cause

- Layer:proxy setting
- Place: default.conf
- What was wrong:
  X-Forwarded-Proto is deleted

## Fix

<!-- What changed, and proof that the original symptom is gone:
     the command from Symptom run again, and its output now. -->

add proxy_set_header X-Forwarded-Proto $scheme;

## Catching it next time

<!-- What would catch this failure before anyone sees the symptom?
     The check script in this pull request, with its result with and without the patch,
     or, if no short script fits, the existing signal that shows it and the command that reads it. -->

A boundary delete an information about TLS, but the app's wanna know whether the request go through TLS

## What would have found it faster

<!-- Looking back at my own investigation: which check should have come first, and what clue pointed to it? -->
