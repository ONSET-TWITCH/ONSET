import { test, beforeEach, afterEach } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { DatabaseSync } from 'node:sqlite';

const DAY = 24 * 60 * 60 * 1000;
const FIRST_DAY = 20_800;
const CODE = 'a-long-private-code-0123456789';
const TABLE = readFileSync(new URL('./usage.sql', import.meta.url), 'utf8');

const realNow = Date.now;
const realError = console.error;
let day;
let db;
let worker;
let nextIp;
let loads = 0;

function fakeD1() {
  const sqlite = new DatabaseSync(':memory:');
  sqlite.exec(TABLE);
  const run = ({ sql, values }) => ({ results: sqlite.prepare(sql).all(...values) });
  return {
    sqlite,
    prepare: (sql) => ({ bind: (...values) => ({ sql, values }) }),
    batch: async (statements) => statements.map(run),
  };
}

beforeEach(async () => {
  day = FIRST_DAY;
  Date.now = () => day * DAY + 1000;
  console.error = () => {};
  db = fakeD1();
  nextIp = 0;
  worker = (await import(`./worker.js?usage=${loads++}`)).default;
});

afterEach(() => {
  Date.now = realNow;
  console.error = realError;
});

const env = (extra = {}) => ({ USAGE: db, STATS_CODE: CODE, ...extra });

function request(path, { method = 'GET', country = 'FR', ip } = {}) {
  nextIp += 1;
  const built = new Request(`https://onset-token.example.workers.dev${path}`, {
    method,
    headers: {
      'CF-Connecting-IP': ip ?? `10.${nextIp >> 16}.${(nextIp >> 8) & 255}.${nextIp & 255}`,
    },
  });
  Object.defineProperty(built, 'cf', { value: country && { country } });
  return built;
}

const count = (gap, { os = 'android', version = '1.3.4', ...options } = {}) =>
  worker.fetch(
    request(`/usage?os=${os}&version=${version}&gap=${gap}`, { method: 'POST', ...options }),
    env(),
  );

const stats = async () => {
  const response = await worker.fetch(request(`/stats/${CODE}`), env());
  assert.equal(response.status, 200);
  return response.json();
};

const rows = () => db.sqlite.prepare('SELECT * FROM usage').all();

test('a device is one more in its country and its version, and nothing else is kept', async () => {
  const response = await count(0, { ip: '203.0.113.7' });
  assert.equal(response.status, 204);
  await count(0, { ip: '203.0.113.8' });

  assert.deepEqual(
    rows().map((row) => ({ ...row })),
    [
      { day: 0, kind: 'total', name: '', gap: 0, n: 2 },
      { day: FIRST_DAY, kind: 'country', name: 'FR', gap: 0, n: 2 },
      { day: FIRST_DAY, kind: 'version', name: 'android 1.3.4', gap: 0, n: 2 },
    ],
  );
  assert.ok(!JSON.stringify(rows()).includes('203.0.113'));
});

test('today, 7 days and 30 days are what real identifiers would give', async () => {
  let seed = 7;
  const random = () => {
    seed = (seed * 1103515245 + 12345) % 2147483648;
    return seed / 2147483648;
  };
  const devices = Array.from({ length: 60 }, (_, i) => ({
    country: ['FR', 'US', 'BR'][i % 3],
    habit: [0.9, 0.3, 0.05][i % 3],
    seen: [],
    known: i % 4 === 0,
  }));
  for (let d = 0; d < 80; d += 1) {
    day = FIRST_DAY + d;
    for (const device of devices) {
      if (random() > device.habit) continue;
      const last = device.seen.at(-1);
      const gap = last === undefined ? (device.known ? -1 : 0) : Math.min(day - last, 31);
      device.seen.push(day);
      assert.equal((await count(gap, { country: device.country })).status, 204);
    }
    if (d % 13 !== 0 && d !== 79) continue;
    const within = (n, list = devices) =>
      list.filter((device) => device.seen.some((s) => s > day - n)).length;
    const seen = await stats();
    assert.equal(seen.today, within(1), `today, day ${d}`);
    assert.equal(seen.week, within(7), `week, day ${d}`);
    assert.equal(seen.month, within(30), `month, day ${d}`);
    assert.equal(seen.total, devices.filter((device) => device.seen.length).length);
    assert.equal(
      seen.newMonth,
      devices.filter((device) => !device.known && device.seen[0] > day - 30).length,
    );
    for (const [country, n] of Object.entries(seen.countries)) {
      assert.equal(n, within(30, devices.filter((device) => device.country === country)));
    }
  }
});

test('the last 30 days are listed one by one, the empty ones too', async () => {
  await count(0);
  day += 2;
  await count(2);
  await count(0);
  const { days } = await stats();
  assert.equal(days.length, 30);
  assert.deepEqual(days.slice(-3), [1, 0, 2]);
});

test('the versions are those of the last full day', async () => {
  await count(0, { version: '1.3.3' });
  await count(0, { version: '1.3.4' });
  await count(0, { version: '1.3.4' });
  day += 1;
  await count(1, { version: '1.3.5' });
  assert.deepEqual((await stats()).versions, { 'android 1.3.4': 2, 'android 1.3.3': 1 });
});

test('nothing counted yet is zeros', async () => {
  const empty = await stats();
  assert.equal(empty.today + empty.week + empty.month + empty.total + empty.newMonth, 0);
  assert.deepEqual(empty.countries, {});
  assert.deepEqual(empty.versions, {});
});

test('an unknown country is counted as XX', async () => {
  for (const country of [null, 'T1', 'fr', 'FRA']) await count(0, { country });
  assert.deepEqual((await stats()).countries, { XX: 4 });
});

test('anything else than a count is refused and not kept', async () => {
  for (const path of [
    '/usage',
    '/usage?os=android&version=1.3.4',
    '/usage?os=windows&version=1.3.4&gap=0',
    '/usage?os=android&version=hello&gap=0',
    '/usage?os=android&version=1.3.4&gap=32',
    '/usage?os=android&version=1.3.4&gap=-2',
    '/usage?os=android&version=1.3.4&gap=1e1',
    '/usage?os=android&version=1.3.4%0A&gap=0',
  ]) {
    const response = await worker.fetch(request(path, { method: 'POST' }), env());
    assert.equal(response.status, 400, path);
  }
  assert.equal((await worker.fetch(request('/usage'), env())).status, 405);
  assert.deepEqual(rows(), []);
});

test('the numbers need the private code', async () => {
  for (const path of ['/stats', '/stats/', '/stats/wrong', `/stats/${CODE}x`]) {
    assert.equal((await worker.fetch(request(path), env())).status, 404, path);
  }
  for (const weak of [undefined, '', 'short']) {
    const response = await worker.fetch(request(`/stats/${weak ?? ''}`), env({ STATS_CODE: weak }));
    assert.equal(response.status, 404);
  }
  const post = await worker.fetch(request(`/stats/${CODE}`, { method: 'POST' }), env());
  assert.equal(post.status, 405);
});

test('one address cannot count without end, nor use up its token requests', async () => {
  const from = { ip: '203.0.113.7' };
  const answers = [];
  for (let i = 0; i < 12; i += 1) answers.push((await count(0, from)).status);
  assert.deepEqual(answers.slice(-2), [429, 429]);
  const token = await worker.fetch(request('/app-token', from), env());
  assert.notEqual(token.status, 429);
});

test('without its database the counter says so, and the rest still answers', async () => {
  const without = env({ USAGE: undefined });
  const path = '/usage?os=android&version=1.3.4&gap=0';
  assert.equal((await worker.fetch(request(path, { method: 'POST' }), without)).status, 503);
  assert.equal((await worker.fetch(request(`/stats/${CODE}`), without)).status, 503);

  db.batch = async () => {
    throw new Error('D1 down');
  };
  assert.equal((await count(0)).status, 503);
});
