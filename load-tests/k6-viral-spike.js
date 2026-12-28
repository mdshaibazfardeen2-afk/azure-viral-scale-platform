// k6 load test: baseline (10k-scale traffic) ramp to a viral spike.
//
// Run:  k6 run load-tests/k6-viral-spike.js -e BASE_URL=https://<your-frontdoor-endpoint>
// Smoke (fast):  k6 run load-tests/k6-viral-spike.js -e BASE_URL=... -e QUICK=1
//
// Scenarios:
//   browse   - read-only health/profile traffic (the majority of real users)
//   mixed    - signups + logins + reads with the ramp (the viral spike)
//
// Thresholds fail the run if p95 latency or the error rate break the SLO.

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

const BASE_URL = __ENV.BASE_URL || 'http://localhost:3000';
const QUICK = __ENV.QUICK === '1';

export const errors = new Rate('errors');
export const signupLatency = new Trend('signup_latency', true);
export const loginLatency = new Trend('login_latency', true);

export const options = QUICK
  ? {
      scenarios: {
        smoke: { executor: 'ramping-vus', startVUs: 1, stages: [{ duration: '10s', target: 10 }, { duration: '20s', target: 20 }, { duration: '5s', target: 0 }], exec: 'mixed' },
      },
      thresholds: { http_req_failed: ['rate<0.05'], http_req_duration: ['p(95)<1500'], errors: ['rate<0.05'] },
    }
  : {
      scenarios: {
        browse: {
          executor: 'constant-vus',
          vus: 20,
          duration: '3m',
          startTime: '0s',
          exec: 'browse',
        },
        spike: {
          executor: 'ramping-arrival-rate',
          startRate: 10,
          timeUnit: '1s',
          preAllocatedVUs: 100,
          maxVUs: 500,
          startTime: '1m',
          stages: [
            { duration: '30s', target: 50 },   // 10x baseline
            { duration: '30s', target: 200 },  // 20x
            { duration: '60s', target: 500 },  // spike
            { duration: '30s', target: 50 },   // cool-down
          ],
          exec: 'mixed',
        },
      },
      thresholds: {
        http_req_failed: ['rate<0.05'],
        http_req_duration: ['p(95)<800'],
        errors: ['rate<0.05'],
      },
    };

function checkResponse(res, label) {
  const ok = check(res, {
    [`${label} status is 2xx/3xx/429`]: (r) => (r.status >= 200 && r.status < 400) || r.status === 429,
    [`${label} responds < 1500ms`]: (r) => r.timings.duration < 1500,
  });
  errors.add(!ok);
  return ok;
}

export function browse() {
  const res = http.get(`${BASE_URL}/health`, { tags: { name: 'health' } });
  checkResponse(res, 'GET /health');
  sleep(Math.random() * 2 + 0.5);
}

export function mixed() {
  const uid = `${__VU}-${__ITER}-${Date.now()}`;
  const email = `loadtest+${uid}@example.test`;

  const health = http.get(`${BASE_URL}/health`, { tags: { name: 'health' } });
  checkResponse(health, 'GET /health');

  const signup = http.post(
    `${BASE_URL}/api/signup`,
    JSON.stringify({ email, password: 'LoadTest-passw0rd!', displayName: `Load Test ${uid}` }),
    { headers: { 'Content-Type': 'application/json', 'Idempotency-Key': uid }, tags: { name: 'signup' } }
  );
  signupLatency.add(signup.timings.duration);
  checkResponse(signup, 'POST /api/signup');

  const login = http.post(
    `${BASE_URL}/api/login`,
    JSON.stringify({ email, password: 'LoadTest-passw0rd!' }),
    { headers: { 'Content-Type': 'application/json' }, tags: { name: 'login' } }
  );
  loginLatency.add(login.timings.duration);
  checkResponse(login, 'POST /api/login');

  sleep(Math.random() * 1.5);
}
