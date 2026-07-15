-- Add contact metadata to rentals so approval workflows can surface both sides' details
ALTER TABLE rentals
  ADD COLUMN IF NOT EXISTS farmer_phone TEXT,
  ADD COLUMN IF NOT EXISTS farmer_email TEXT,
  ADD COLUMN IF NOT EXISTS company_phone TEXT,
  ADD COLUMN IF NOT EXISTS company_email TEXT;

-- Backfill existing rows with the current profile data when possible
UPDATE rentals AS r
SET
  farmer_phone = COALESCE(r.farmer_phone, u.phone),
  farmer_email = COALESCE(r.farmer_email, u.email)
FROM users AS u
WHERE r.farmer_id = u.id;

UPDATE rentals AS r
SET
  company_phone = COALESCE(r.company_phone, u.phone),
  company_email = COALESCE(r.company_email, u.email)
FROM equipment AS e
JOIN users AS u ON u.id = e.company_id
WHERE r.equipment_id = e.id;
