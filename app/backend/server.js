// Starter API for the Azure Viral-Scale Platform.
// Replace with your own full-stack app - this is only here so the pipeline works end-to-end.
//
// Routes:  GET /health   POST /api/signup   POST /api/login
// Env:    PORT (default 3000)
//         RATE_LIMIT_PER_MIN (default 120 requests/minute per IP)

const express = require('express');
const crypto = require('crypto');

const app = express();
app.use(express.json({ limit: '100kb' }));

const PORT = Number(process.env.PORT || 3000);
const RATE_LIMIT_PER_MIN = Number(process.env.RATE_LIMIT_PER_MIN || 120);

// In-memory stores (replace with Azure SQL + Redis in the real app)
const users = new Map();          // email -> { id, email, passwordHash, createdAt }
const idempotency = new Map();    // Idempotency-Key -> userId
const rateWindow = new Map();     // ip -> { count, resetAt }

function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const hash = crypto.scryptSync(password, salt, 64).toString('hex');
  return `${salt}:${hash}`;
}

function verifyPassword(password, stored) {
  const [salt, hash] = String(stored).split(':');
  const check = crypto.scryptSync(password, salt, 64).toString('hex');
  return crypto.timingSafeEqual(Buffer.from(hash, 'hex'), Buffer.from(check, 'hex'));
}

// Simple per-IP rate limiter (Redis INCR in the real app - see ADR 0003)
app.use((req, res, next) => {
  const ip = req.ip || req.socket.remoteAddress || 'unknown';
  const now = Date.now();
  const entry = rateWindow.get(ip);
  if (!entry || now > entry.resetAt) {
    rateWindow.set(ip, { count: 1, resetAt: now + 60_000 });
    return next();
  }
  entry.count += 1;
  if (entry.count > RATE_LIMIT_PER_MIN) {
    res.set('Retry-After', '60');
    return res.status(429).json({ error: 'rate_limited' });
  }
  next();
});

app.get('/health', (_req, res) => {
  res.json({ status: 'ok', uptimeSeconds: Math.round(process.uptime()) });
});

app.post('/api/signup', (req, res) => {
  const { email, password, displayName } = req.body || {};
  if (!email || !password || String(password).length < 8) {
    return res.status(400).json({ error: 'invalid_request', detail: 'email and password (8+ chars) required' });
  }
  const key = req.get('Idempotency-Key');
  if (key && idempotency.has(key)) {
    return res.status(200).json({ id: idempotency.get(key), idempotent: true });
  }
  const normalised = String(email).trim().toLowerCase();
  if (users.has(normalised)) {
    return res.status(409).json({ error: 'already_exists' });
  }
  const user = {
    id: crypto.randomUUID(),
    email: normalised,
    displayName: displayName || null,
    passwordHash: hashPassword(String(password)),
    createdAt: new Date().toISOString(),
  };
  users.set(normalised, user);
  if (key) idempotency.set(key, user.id);
  // In the real app: enqueue welcome email to Service Bus (signup-emails) instead of sending here.
  return res.status(201).json({ id: user.id, email: user.email });
});

app.post('/api/login', (req, res) => {
  const { email, password } = req.body || {};
  if (!email || !password) return res.status(400).json({ error: 'invalid_request' });
  const user = users.get(String(email).trim().toLowerCase());
  if (!user || !verifyPassword(String(password), user.passwordHash)) {
    return res.status(401).json({ error: 'invalid_credentials' });
  }
  return res.status(200).json({ id: user.id, email: user.email });
});

app.use((_req, res) => res.status(404).json({ error: 'not_found' }));

app.listen(PORT, () => {
  console.log(`starter API listening on :${PORT}`);
});
