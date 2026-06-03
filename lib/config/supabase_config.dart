/// Supabase configuration
/// 
/// To set up:
/// 1. Create a project at https://supabase.com
/// 2. Copy your project URL and anon key
/// 3. Update these constants with your values
/// 4. Run the SQL schema from supabase/migrations/001_initial_schema.sql in Supabase SQL editor
library;

class SupabaseConfig {
  // TODO: Replace with your actual Supabase URL
  static const String supabaseUrl = 'https://bnouqargipyncpxcyumv.supabase.co';
  
  // TODO: Replace with your actual Supabase anon key
  static const String supabaseAnonKey = 'sb_publishable_9nZ7pYkrdGyLA_2rtm-9zA_p4xtM5r7';

  // Storage bucket used for equipment images.
  // Ensure this bucket exists in your Supabase Storage settings.
  static const String storageBucket = 'equipment-images';
  
  // You can also use environment variables for production
  // static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  // static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
}
