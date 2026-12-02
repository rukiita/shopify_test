# Problem 5: curl stops with a certificate error after the certificate was renewed

Issue: #143

- Started: HH:MM
- Finished: HH:MM
- Hints: none / <the hint, and when I took it>
- AI: not used / used from HH:MM for …

<!-- Guidance is in comments like this one; it does not render, so it can stay.
     Every claim points to a command and its output. -->

## Symptom

SSL certificate problem : self signed certificate

```
% VERBOSE=1 practice/scripts/send-webhook.sh
* Host localhost:8443 was resolved.
* IPv6: ::1
* IPv4: 127.0.0.1
*   Trying [::1]:8443...
* Connected to localhost (::1) port 8443
* ALPN: curl offers h2,http/1.1
* (304) (OUT), TLS handshake, Client hello (1):
*  CAfile: /Users/lukiita/Project/shopify_test/practice/certs/localhost.crt
*  CApath: none
* (304) (IN), TLS handshake, Server hello (2):
* (304) (IN), TLS handshake, Unknown (8):
* (304) (IN), TLS handshake, Certificate (11):
* SSL certificate problem: self signed certificate
* Closing connection
curl: (60) SSL certificate problem: self signed certificate
More details here: https://curl.se/docs/sslcerts.html
```

## Investigation

<!-- One row per check. The first hypothesis is written before anything else, without AI.
     A new hypothesis starts a new row. -->

| Hypothesis                           | Check (command)                                                    | Result                                                                            | So     |
| ------------------------------------ | ------------------------------------------------------------------ | --------------------------------------------------------------------------------- | ------ |
| nginx doesn't update ssl certificate | docker compose -f practice/compose.yaml exec nginx nginx -s reload | 2026/12/02 14:18:09 [notice] 31#31: signal process started                        | reload |
|                                      | VERBOSE=1 practice/scripts/send-webhook.sh                         | SSL: no alternative certificate subject name matches target host name 'localhost' | reload |

## Cause

- Layer:appication
- Place: nginx certificate setting
- What was wrong:
  nginx doesnt update SSL certificate.

## Fix

docker compose -f practice/compose.yaml exec nginx nginx -s reload
2026/12/02 14:48:12 [notice] 63#63: signal process started
lukiita@iMac shopify_test % practice/scripts/send-webhook.sh
HTTP/1.1 200 OK
Server: nginx/1.27.5
Date: Wed, 02 Dec 2026 14:48:20 GMT
Transfer-Encoding: chunked
Connection: keep-alive

## Catching it next time

<!-- What would catch this failure before anyone sees the symptom?
     The check script in this pull request, with its result with and without the patch,
     or, if no short script fits, the existing signal that shows it and the command that reads it. -->

## What would have found it faster

<!-- Looking back at my own investigation: which check should have come first, and what clue pointed to it? -->
