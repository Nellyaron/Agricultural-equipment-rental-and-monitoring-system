-- Add company_name column to equipment table for denormalized company name access
ALTER TABLE equipment ADD COLUMN company_name TEXT;

-- Populate existing equipment with company names from users table
UPDATE equipment
SET company_name = (SELECT name FROM users WHERE users.id = equipment.company_id);

-- Optionally enforce non-null company names going forward
ALTER TABLE equipment ALTER COLUMN company_name SET NOT NULL;

-- Create a trigger to automatically populate company_name on new equipment inserts
CREATE OR REPLACE FUNCTION sync_equipment_company_name_on_insert()
RETURNS TRIGGER AS $$
BEGIN
  SELECT name INTO NEW.company_name FROM users WHERE id = NEW.company_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER equipment_sync_company_name_insert
BEFORE INSERT ON equipment
FOR EACH ROW
EXECUTE FUNCTION sync_equipment_company_name_on_insert();

-- Create a trigger to keep company_name synced when a company changes their profile name
CREATE OR REPLACE FUNCTION sync_equipment_company_name_on_user_update()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.name != OLD.name THEN
    UPDATE equipment SET company_name = NEW.name WHERE company_id = NEW.id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER users_sync_equipment_company_name
AFTER UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION sync_equipment_company_name_on_user_update();
