# Problem 3: 502 Bad Gateway with both containers up

Issue: #139

- Started: 15:56
- Finished: HH:MM
- Hints: none / <the hint, and when I took it>
- AI: not used / used from HH:MM for …

<!-- Guidance is in comments like this one; it does not render, so it can stay.
     Every claim points to a command and its output. -->

## Symptom

<!-- The command I ran and its output or error, exactly as I saw it. -->

```
$ docker compose -f practice/compose.yaml logs nginx
nginx-1  | 2026/12/02 06:19:21 [error] 21#21: *1 connect() failed (111: Connection refused) while connecting to upstream, client: 192.168.65.1, server: localhost, request: "POST /webhooks/orders HTTP/1.1", upstream: "http://172.21.0.2:3001/webhooks/orders", host: "localhost:8443"
nginx-1  | 192.168.65.1 - - [02/Dec/2026:06:19:21 +0000] "POST /webhooks/orders HTTP/1.1" 502 157 "-" "curl/8.7.1" "-"
```

```
% docker compose -f practice/compose.yaml logs app
app-1  | [react-router-serve] http://localhost:3000 (http://0.0.0.0:3000)
```

## Investigation

<!-- One row per check. The first hypothesis is written before anything else, without AI.
     A new hypothesis starts a new row. -->

| Hypothesis | Check (command) | Result | So |
|---|---|---|---|
|port mismatch|In app.env, change 3000 to 3001|---|---|
|port mismatch|In default.conf, change 3001 into 3000 | | |

## Cause

- Layer: proxy
- Place: nginx port setting
- What was wrong:
  app's container set 3000 as indicating that I wait requests at this port explicitly.but first, I change app's port which is against for desing direction.

## Fix

so I change nginx port setting.

## Catching it next time

I'm gonna decide from which side should I change.

## What would have found it faster

A proxy has two connections.
