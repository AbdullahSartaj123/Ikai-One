-- Ikai.One courier partner and service catalogue.
-- Partner credentials are intentionally not stored in PostgreSQL; integrations use Worker secrets.
BEGIN;

CREATE TABLE IF NOT EXISTS ikai.courier_partners (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE CHECK (code ~ '^[A-Z0-9_-]{2,30}$'),
  name text NOT NULL CHECK (length(trim(name)) BETWEEN 2 AND 120),
  integration_status text NOT NULL DEFAULT 'not_connected'
    CHECK (integration_status IN ('not_connected','sandbox','connected','paused')),
  is_active boolean NOT NULL DEFAULT false,
  support_email text,
  support_phone text,
  notes text,
  created_by uuid REFERENCES ikai.users(id) ON DELETE SET NULL,
  updated_by uuid REFERENCES ikai.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS ikai.courier_services (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  courier_partner_id uuid NOT NULL REFERENCES ikai.courier_partners(id) ON DELETE CASCADE,
  code text NOT NULL CHECK (code ~ '^[A-Z0-9_-]{2,40}$'),
  name text NOT NULL CHECK (length(trim(name)) BETWEEN 2 AND 120),
  service_type text NOT NULL DEFAULT 'standard'
    CHECK (service_type IN ('standard','express','same_day','overnight','reverse','other')),
  is_active boolean NOT NULL DEFAULT false,
  supports_cod boolean NOT NULL DEFAULT false,
  supports_reverse boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (courier_partner_id, code)
);

CREATE INDEX IF NOT EXISTS courier_partners_active_idx
  ON ikai.courier_partners (is_active, name);
CREATE INDEX IF NOT EXISTS courier_services_partner_active_idx
  ON ikai.courier_services (courier_partner_id, is_active, name);

COMMIT;
