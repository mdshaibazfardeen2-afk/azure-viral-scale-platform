# App (starter)

Bring **any** full-stack app here — the challenge is about Azure, not the app code.

```
app/
├── backend/          ← starter Node.js/Express API (place-holder; swap in yours or a borrowed app)
│   ├── server.js     ← GET /health, POST /api/signup, POST /api/login
│   ├── package.json
│   └── Dockerfile
└── frontend/         ← your frontend (React/Vue/etc.) — serve static assets from Front Door/CDN
```

## The starter API

A tiny Express API so the pipeline can be tested end-to-end before your app is ready:

| Route | Purpose |
|---|---|
| `GET /health` | health probe (Front Door origin probe uses this) |
| `POST /api/signup` | creates a user (in-memory), honours `Idempotency-Key`, returns 201 |
| `POST /api/login` | checks email/password, returns 200 |

It reads env vars set by `infra/bicep/modules/compute.bicep` (`APPINSIGHTS_CONNECTION_STRING`,
`REDIS_HOST`, `REDIS_PORT`, `SQL_SERVER`, `SQL_DATABASE`, `SERVICE_BUS_NAMESPACE`) — wire them in when you
replace the starter with your real backend (Azure SQL + Redis + Service Bus).

## Run locally

```bash
cd app/backend
npm install
npm start          # http://localhost:3000/health
```

## Container

```bash
docker build -t viral-api ./app/backend
docker run -p 3000:3000 viral-api
```
