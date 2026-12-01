# Problem N: <symptom>

Issue: #Connection failed in nginx logs

## Symptom

What I saw, exactly: the command or page, and the output or error.

### nginx log

nginx-1 | 2026/12/01 06:12:12 [error] 22#22: *1 connect() failed (111: Connection refused) while connecting to upstream, client: 192.168.65.1, server: localhost, request: "POST /webhooks/orders HTTP/1.1", upstream: "http://172.21.0.2:3000/webhooks/orders", host: "localhost:8443"

### host log

lukiita@iMac shopify_test % VERBOSE=1 practice/scripts/send-webhook.sh

- Host localhost:8443 was resolved.
- IPv6: ::1
- IPv4: 127.0.0.1
- Trying [::1]:8443...
- Connected to localhost (::1) port 8443

### app log

app-1 | [shopify-api/INFO] version 15.0.1, environment React Router
app-1 | [react-router-serve] http://localhost:3000 (http://127.0.0.1:3000)

## First hypothesis (no AI, written at HH:MM)

port mismatch

## Investigation

| Time | What I checked | Command                                            | What it showed              | Conclusion                                                                                    |
| ---- | -------------- | -------------------------------------------------- | --------------------------- | --------------------------------------------------------------------------------------------- |
| 3:30 | port           | VERBOSE=1 practice/scripts/send-webhook.sh         | host can connect to nginx   | A webhook from host could be sent to app which mean app's can work in the meaning of running. |
| 3:40 | port and IP    | docker compose -f practice/compose.yaml logs nginx | upstream from server to app | nginx server is running and host can access to the server from port 8443.                     |
| 3:50 | port and IP    | docker compose -f practice/compose.yaml logs app   | app's port and IP           | app's IP is loop back address                                                                 |

## Cause

The layer, the component, and what was wrong.

app's IP address is wrong

## Fix

In app.env, change loopback address to 0.0.0.0

## Catching it next time

We should understand the boundary between each host and indicationg notes in CLI.

## What would have found it faster

Overview the stucture of system , IP and ports

## Time and AI use

- Total: N minutes
- AI: not used / used at HH:MM for …
