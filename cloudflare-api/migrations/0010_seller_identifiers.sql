BEGIN;

CREATE SEQUENCE IF NOT EXISTS ikai.seller_id_seq START WITH 1;

ALTER TABLE ikai.organizations
  ADD COLUMN IF NOT EXISTS seller_id text;

WITH numbered AS (
  SELECT id, row_number() OVER (ORDER BY created_at, id) AS rn
  FROM ikai.organizations
  WHERE seller_id IS NULL OR seller_id = ''
)
UPDATE ikai.organizations o
SET seller_id = 'IKS-' || lpad(numbered.rn::text, 6, '0')
FROM numbered
WHERE o.id = numbered.id;

SELECT setval(
  'ikai.seller_id_seq',
  GREATEST(COALESCE((SELECT max(NULLIF(substring(seller_id FROM 5), '')::bigint)
    FROM ikai.organizations WHERE seller_id ~ '^IKS-[0-9]{6,}$'), 0), 1),
  true
);

ALTER TABLE ikai.organizations
  ALTER COLUMN seller_id SET DEFAULT ('IKS-' || lpad(nextval('ikai.seller_id_seq')::text, 6, '0'));

ALTER TABLE ikai.organizations
  ALTER COLUMN seller_id SET NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS organizations_seller_id_uidx
  ON ikai.organizations (seller_id);

COMMIT;
