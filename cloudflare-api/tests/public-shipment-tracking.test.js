import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const api = readFileSync(new URL('../src/index.js', import.meta.url), 'utf8');
const ui = readFileSync(new URL('../../src/pages/Shipments.jsx', import.meta.url), 'utf8');
const migration = readFileSync(new URL('../migrations/0011_public_tracking_tokens.sql', import.meta.url), 'utf8');

test('public tracking uses a separate high-entropy token and returns only public-safe shipment fields', () => {
  assert.match(migration, /public_tracking_token/);
  assert.match(migration, /gen_random_uuid\(\)/);
  assert.match(migration, /UNIQUE INDEX.*public_tracking_token/s);
  assert.match(api, /\/api\/public\/tracking\//);
  assert.match(api, /WHERE s\.public_tracking_token =/);
  assert.match(api, /courier_booking_confirmed/);
  assert.doesNotMatch(api.slice(api.indexOf('const publicTrackingMatch'), api.indexOf('const eventMatch')), /customer_phone|customer_email|street_address|amount/);
});

test('public tracking route does not require a seller session and validates token shape', () => {
  const route = api.slice(api.indexOf('const publicTrackingMatch'), api.indexOf('const eventMatch'));
  assert.doesNotMatch(route, /authenticate\(request, env\)/);
  assert.match(route, /publicTrackingMatch/);
  assert.match(route, /[a-f0-9]/i);
});

test('seller shipment UI uses opaque public token rather than internal shipment number', () => {
  assert.match(ui, /publicTrackingToken/);
  assert.match(ui, /\/api\/public\/tracking\//);
  assert.doesNotMatch(ui, /to=\{'\/track\/'\+shipment\.awb\}/);
});
