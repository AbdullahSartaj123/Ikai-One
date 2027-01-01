import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

const migration = await readFile(new URL("../migrations/0012_courier_partner_catalogue.sql", import.meta.url), "utf8");
const api = await readFile(new URL("../src/index.js", import.meta.url), "utf8");
const sellerUi = await readFile(new URL("../../src/pages/LogisticsTools.jsx", import.meta.url), "utf8");

test("courier catalogue schema constrains integration and service states", () => {
  assert.match(migration, /CREATE TABLE IF NOT EXISTS ikai\.courier_partners/);
  assert.match(migration, /CREATE TABLE IF NOT EXISTS ikai\.courier_services/);
  assert.match(migration, /not_connected.*sandbox.*connected.*paused/s);
  assert.match(migration, /UNIQUE \(courier_partner_id, code\)/);
  assert.doesNotMatch(migration, /api_key|secret|password/i);
});

test("seller courier catalogue exposes only active connected partners and active services", () => {
  assert.match(api, /url\.pathname === "\/api\/courier-partners"/);
  assert.match(api, /p\.is_active = true AND p\.integration_status = 'connected'/);
  assert.match(api, /s\.is_active = true/);
  assert.match(api, /Authentication required/);
});

test("platform courier administration is protected by platform-admin authorization", () => {
  const adminStart = api.indexOf('if (url.pathname.startsWith("/api/admin/"))');
  const adminEnd = api.indexOf('if (url.pathname === "/api/inventory"', adminStart);
  const adminBlock = api.slice(adminStart, adminEnd > adminStart ? adminEnd : adminStart + 60000);
  assert.match(adminBlock, /if \(!user\.isPlatformAdmin\)/);
  assert.match(adminBlock, /courier_partner_created/);
  assert.match(adminBlock, /courier_partner_updated/);
  assert.match(adminBlock, /courier-services/);
});

test("seller courier page uses API data and does not display seeded demo courier metrics", () => {
  assert.match(sellerUi, /apiRequest\('\/api\/courier-partners'\)/);
  assert.match(sellerUi, /No connected courier partners yet/);
  assert.doesNotMatch(sellerUi.slice(sellerUi.indexOf("export function CourierPartners"), sellerUi.indexOf("export function RateCalculator")), /initialCouriers/);
});
