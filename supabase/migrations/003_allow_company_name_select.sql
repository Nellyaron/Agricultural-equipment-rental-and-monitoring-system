-- Allow authenticated users to read company profile names for equipment listings
CREATE POLICY "Allow equipment viewers to read company profile names" ON users
  FOR SELECT USING (
    auth.uid() = id OR
    id IN (SELECT company_id FROM equipment)
  );
