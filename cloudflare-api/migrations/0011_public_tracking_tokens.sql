-- Add high-entropy public tracking tokens. The token is separate from the internal shipment number.
ALTER TABLE ikai.shipment_records
  ADD COLUMN IF NOT EXISTS public_tracking_token text;

UPDATE ikai.shipment_records
SET public_tracking_token = replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '')
WHERE public_tracking_token IS NULL;

ALTER TABLE ikai.shipment_records
  ALTER COLUMN public_tracking_token SET DEFAULT (replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '')),
  ALTER COLUMN public_tracking_token SET NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS shipment_records_public_tracking_token_uidx
  ON ikai.shipment_records (public_tracking_token);
