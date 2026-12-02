# Problem N: <symptom>

Issue: #

## Symptom

Failed to connect to localhost port 8443

## First hypothesis (no AI, written at HH:MM)

I dont have any idea.

## Investigation

| Time | What I checked | Command | What it showed | Conclusion |
| 11:24| nginx logs | docker compose -f practice/compose.yaml logs nginx | it doesnt found in upstream "api:3000" | dmain is wrong? |
|11:32| localhost:8443 was resolved but tcp failed |VERBOSE=1 practice/scripts/send-webhook.sh | - |port8443 or ip is missing|
|12:24| localhost:8443 was resolved but tcp failed |URL=http://localhost:8080/webhooks/orders VERBOSE=1 practice/scripts/send-webhook.sh | - | ip is missing|
|12:32| a process for port 8443 is missing |lsof -nP -iTCP:8443 -sTCP:LISTEN | - | process is missing|
|12:50| nginx status |docker compose -f practice/compose.yaml ps -a| Exited (1) 2 hours ago | boot was failed|
|12:32| a process for port 8443 is missing |lsof -nP -iTCP:8443 -sTCP:LISTEN | - | process is missing|
|13:05| nginx logs |docker compose -f practice/compose.yaml logs nginx| An upstream from nginx to app is wrong |change domain setting of nginx|

## Cause

api doesnt have IP, DNS cant solve dns

## Fix

In default.conf,change api to app.

## Catching it next time

first, check whether each host runs

## What would have found it faster

I should have run docker compose ps -a first. A container that is not running explains closed ports better than a wrong port number, and its logs show why it stopped.

## Time and AI use

- Total: N minutes
- AI: not used / used at HH:MM for …
