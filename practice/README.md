# Debugging practice

A place to practise debugging on this app, with the web fundamentals first: TCP, DNS, proxies, TLS, HTTP and the browser. It lives on the `practice/debugging` branch. `main` stays as submitted.

## How it works

1. **Claude writes a problem.** It breaks one thing in this app or in the setup below, and hands it over as a patch file outside the repository. Only the symptom goes into an issue labelled `practice`.
2. **I solve it.** I apply the patch locally, reproduce the symptom, and find the cause.
3. **I record it in a pull request** to `practice/debugging`. The patch itself is never committed. The pull request holds:
   - a test or check script that catches this failure
   - the correct configuration, where the problem was in the setup
   - the investigation, written with [TEMPLATE.md](TEMPLATE.md)

### Rules

- For the first 15 minutes of each problem I do not use AI. I write my first hypothesis before anything else.
- If I use AI after that, the write-up says when and for what.
- Every claim in a write-up points to a command and its output.

### Lessons

Ways of thinking that carry over from one problem to the next are collected in [engineering-thinking.md](engineering-thinking.md) (in Japanese). After each problem, I add what it taught me there.

## The setup

```mermaid
flowchart LR
  C[curl / browser] -->|HTTPS :8443<br/>HTTP :8080| N[nginx<br/>TLS, reverse proxy]
  N -->|HTTP :3000| A[app<br/>npm start]
  A --> D[(SQLite<br/>inside the container)]
```

The app runs as a production build with dummy Shopify credentials from [app.env](app.env). Nothing here talks to a real store. Pages under `/app` need a Shopify session and are not reachable this way; webhooks are, because they only need a valid signature.

### Requirements

- Docker with Compose v2
- `openssl` and `curl`

### Start

From the repository root:

```bash
practice/scripts/make-cert.sh          # self-signed certificate for localhost, once
docker compose -f practice/compose.yaml up --build
```

### Check that it works

```bash
practice/scripts/send-webhook.sh                  # signed: expect HTTP 200
TAMPER=1 practice/scripts/send-webhook.sh         # body changed after signing: expect HTTP 401
URL=http://localhost:8080/webhooks/orders practice/scripts/send-webhook.sh   # plain HTTP through nginx
```

`send-webhook.sh` signs [fixtures/orders-create.json](fixtures/orders-create.json) with the secret in `app.env`, the way Shopify signs a delivery. A 200 means the signature was accepted. The app then finds no session for the dummy shop and stops, so nothing is written.

Stop with `docker compose -f practice/compose.yaml down`. The database lives inside the container, so this also resets it.

## Problems

Symptoms only. Each links to its issue and, once solved, its pull request. Problems 0, 10 and 11 involve pages under `/app` or the Shopify admin, so they also need the development store; their issues say how to run them.

| # | Layer | Symptom | Issue | PR | Time |
|---|---|---|---|---|---|
| 0 | Tunnel | The Shopify admin opens `https://example.com`, then a tunnel URL that refuses to connect | #128 | | |
| 1 | TCP | nginx answers 502 although the app has started | #132 | #133 | |
| 2 | DNS | nginx does not start | #134 | #135 | |
| 3 | Proxy | 502 Bad Gateway | #139 | #140 | |
| 4 | Proxy | Webhooks fail with 504 although the app finishes them | #141 | #142 | |
| 5 | TLS | `curl` stops with a certificate error | #143 | #144 | |
| 6 | HTTP | Every signed webhook is rejected with 401 | #145 | #147 | |
| 7 | HTTP | A signed webhook gets 401 over HTTPS but 200 over HTTP | #146 | #148 | |
| 8 | HTTP | After switching to HTTPS, the redirects never end | #149 | #150 | |
| 9 | HTTP | The status page keeps showing the same time | #151 | #152 | |
| 10 | Browser | Inside the Shopify admin, the app does not appear | | | |
| 11 | Browser | Inside the Shopify admin, a setting is not kept | | | |
| 12 | HTTP | The CSV opened in Excel shows Japanese tags as garbage | | | |
| 13 | Database | Sending webhooks at the same time makes some fail | | | |
| 14 | Logic | An update made in the same second is not applied | | | |
