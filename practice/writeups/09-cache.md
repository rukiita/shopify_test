# Problem 9: The status page keeps showing the same time

Issue: #151

- Started: 15:47
- Finished: HH:MM
- Hints: none / <the hint, and when I took it>
- AI: used from 16:39 for answer confirmation

<!-- Guidance is in comments like this one; it does not render, so it can stay.
     Every claim points to a command and its output. -->

## Symptom

<!-- The command I ran and its output or error, exactly as I saw it. -->

```
curl -s --cacert practice/certs/localhost.crt https://localhost:8443/status
curl -s --cacert practice/certs/localhost.crt https://localhost:8443/status

docker compose -f practice/compose.yaml logs app
app-1  | POST /webhooks/orders 200 - - 23.299 ms
app-1  | POST /webhooks/orders 200 - - 9.467 ms
app-1  | GET /status 200 - - 7.339 ms
app-1  | GET /status 200 - - 5.600 ms
app-1  | POST /webhooks/orders 200 - - 15.375 ms

the requests weren't written once in app's log.
```

## Investigation

<!-- Rows 1–4 use outputs I saw during the investigation.
     Rows marked TODO: run the command and paste the real output before merging. -->

| Hypothesis                                                      | Check (command)                                                                                                                                                                                               | Result                                                                                                                                | So                                                                                                                          |
| --------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| 1. The app keeps returning an old time                          | `curl -s --cacert practice/certs/localhost.crt https://localhost:8443/status`, twice, seconds apart                                                                                                           | Both: `"now":"2026-12-04T06:27:21.553Z"`                                                                                              | The answer does not change between requests. Whether the app or someone in front of it produced it is not visible here      |
| 2. The second request never reached the app                     | `docker compose -f practice/compose.yaml logs app`                                                                                                                                                            | Only `POST /webhooks/orders 200` lines; no `GET /status` line for the repeated requests                                               | Absence of a log line is evidence: the repeated requests stopped before the app. Someone in front of it answered            |
| 3. The app itself returns a fresh time and says not to store it | TODO: `docker compose -f practice/compose.yaml exec app node -e "fetch('http://127.0.0.1:3000/status').then(async r => { console.log(r.headers.get('cache-control')); console.log(await r.text()) })"`, twice | TODO: expected `no-store` and a different `now` each time                                                                             | If so: asked directly, the app answers fresh every time and says `Cache-Control: no-store`. The old answer comes from nginx |
| 4. nginx stores responses and ignores the app's instruction     | Read `practice/nginx/default.conf`                                                                                                                                                                            | Both `location /` blocks have `proxy_cache practice;`, `proxy_cache_valid 200 10m;` and `proxy_ignore_headers Cache-Control Expires;` | nginx keeps 200 responses for 10 minutes and does not read `Cache-Control`, so the app's `no-store` has no effect           |
| 5. This only happens over HTTPS                                 | TODO: `curl -s http://localhost:8080/status`, twice                                                                                                                                                           | TODO                                                                                                                                  | The same three lines are in the 8080 block too, so HTTP should show the same old time. Not specific to HTTPS                |
| 6. Removing `proxy_ignore_headers` fixes `/status`              | Comment out the line, recreate nginx (clears stored responses), `curl` `/status` twice                                                                                                                        | `"now":"2026-12-04T07:26:44.643Z"`, then `"now":"2026-12-04T07:26:47.703Z"`                                                           | With the line gone, nginx follows the app's `no-store` and asks the app every time                                          |

## Cause

- Layer: proxy (nginx's response cache)
- Place: `practice/nginx/default.conf`, `proxy_ignore_headers Cache-Control Expires;` in both `location /` blocks
- What was wrong: the app marks `/status` with `Cache-Control: no-store`, but nginx was told to ignore that header. With the instruction ignored, `proxy_cache_valid 200 10m` applied to `/status` as well, so nginx returned the first response for 10 minutes without asking the app.

How nginx decides, which is what I had not understood at first:

1. `proxy_cache` turns caching on for the location
2. If the app's response says how to cache it (`Cache-Control`, `Expires`), nginx follows that
3. Only if the response says nothing does `proxy_cache_valid` apply

`proxy_ignore_headers` removes step 2, so every response falls through to step 3. None of these settings act on the app; they decide whether nginx listens to it.

## Fix

Removed `proxy_ignore_headers Cache-Control Expires;` from both `location /` blocks. `proxy_cache` and `proxy_cache_valid` stay, so responses that say nothing about caching are still stored and the app's load is still reduced; responses marked `no-store` are no longer stored.

Considered instead: excluding only `/status` in nginx. Rejected, because the app already says which of its responses may be stored. Listening to it keeps that decision in one place, where the response is made.

Proof, after recreating nginx (which also drops what it had stored):

```
$ curl -s --cacert practice/certs/localhost.crt https://localhost:8443/status
{"status":"ok","now":"2026-12-04T07:26:44.643Z"}
$ curl -s --cacert practice/certs/localhost.crt https://localhost:8443/status
{"status":"ok","now":"2026-12-04T07:26:47.703Z"}
```

TODO: Caching still works for responses without instructions: two requests to / leave one line in the app log.

```
$ docker compose -f practice/compose.yaml logs app | grep -E "(GET|HEAD) / "
app-1 | GET / 200 - - 19.879 ms
```

## Catching it next time

Request `/status` twice a second apart and compare `now`: it must differ. A short script can do it:

```bash
a=$(curl -s --cacert practice/certs/localhost.crt https://localhost:8443/status)
sleep 1
b=$(curl -s --cacert practice/certs/localhost.crt https://localhost:8443/status)
[ "$a" != "$b" ] && echo "OK: /status is live" || { echo "NG: /status is cached"; exit 1; }
```

With the patch applied it prints `NG`; without it, `OK`. An `X-Cache-Status` header on responses also shows `HIT` where nothing should be stored.

## What would have found it faster

There was no error anywhere, because a cache returns an old success, not a failure. The first clue was the missing `GET /status` line in the app log: the requests never reached the app. From there, asking the app directly (row 3) and comparing it with the answer through nginx would have pointed at nginx in two commands, before reading any configuration.
