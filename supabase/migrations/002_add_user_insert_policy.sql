-- Add INSERT policy for users table to allow user registration and profile creation
CREATE POLICY "Users can insert their own profile" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);
