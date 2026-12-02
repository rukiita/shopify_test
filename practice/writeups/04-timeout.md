# Problem 4: Webhooks fail with 504 although the app finishes them

Issue: #141

- Started: 17:00
- Finished: HH:MM
- Hints: none / <the hint, and when I took it>
- AI: not used / used from HH:MM for …

<!-- Guidance is in comments like this one; it does not render, so it can stay.
     Every claim points to a command and its output. -->

## Symptom

<!-- The command I ran and its output or error, exactly as I saw it. -->

```
% VERBOSE=1 practice/scripts/send-webhook.sh
< HTTP/1.1 504 Gateway Time-out
< Server: nginx/1.27.5
< Date: Wed, 02 Dec 2026 07:55:21 GMT
< Content-Type: text/html
< Content-Length: 167
< Connection: keep-alive
<
<html>
<head><title>504 Gateway Time-out</title></head>
<body>
<center><h1>504 Gateway Time-out</h1></center>
<hr><center>nginx/1.27.5</center>
</body>
</html>
```

```
docker compose -f practice/compose.yaml logs nginx
nginx-1  | 2026/12/02 07:53:03 [error] 21#21: *1 connect() failed (111: Connection refused) while connecting to upstream, client: 192.168.65.1, server: localhost, request: "POST /webhooks/orders HTTP/1.1", upstream: "http://172.21.0.2:3000/webhooks/orders", host: "localhost:8443"
nginx-1  | 192.168.65.1 - - [02/Dec/2026:07:53:03 +0000] "POST /webhooks/orders HTTP/1.1" 502 157 "-" "curl/8.7.1" "-"
nginx-1  | 2026/12/02 07:55:21 [error] 22#22: *3 upstream timed out (110: Operation timed out) while reading response header from upstream, client: 192.168.65.1, server: localhost, request: "POST /webhooks/orders HTTP/1.1", upstream: "http://172.21.0.2:3000/webhooks/orders", host: "localhost:8443"
nginx-1  | 192.168.65.1 - - [02/Dec/2026:07:55:21 +0000] "POST /webhooks/orders HTTP/1.1" 504 167 "-" "curl/8.7.1" "-"
```

## Investigation

<!-- One row per check. The first hypothesis is written before anything else, without AI.
     A new hypothesis starts a new row. -->

| Hypothesis | Check (command) | Result | So |
|---|---|---|---|
|a webhook could be sent but app's process is something wrong|docker compose -f practice/compose.yaml logs app|app-1 \| POST /webhooks/orders - - - - ms|---|
|nginx was timedout|192.168.65.1 - - [02/Dec/2026:07:55:21 +0000] "POST /webhooks/orders HTTP/1.1" 504 167 "-" "curl/8.7.1" "-"|nginx timeout setting may be the root cause| check setting|
|if I know a diffrence between real round-trip and nginx setting time,we can decide whether fixing nginx setting or app's process|time practice/scripts/send-webhook.sh|practice/scripts/send-webhook.sh 0.01s user 0.03s system 1% cpu 2.113 total| fix nginx setting|

## Cause

- Layer:proxy
- Place: default.conf,proxy_read_timeout
- What was wrong:

## Fix

there are two solutions.
1.fix timeout seconds
2."await new Promise((resolve) => setTimeout(resolve, 3_000));"

## Catching it next time

if we look at 504, we should check timeout setting and dominate process

## What would have found it faster

check the status -> trace data flow
