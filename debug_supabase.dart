import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'lib/config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  final client = Supabase.instance.client;
  final response = await client.from('equipment').select('*, users(name)');
  print('R: ${response.runtimeType}');
  print(response);
  final response2 = await client.from('equipment').select('*, users!company_id(name)');
  print('R2: ${response2.runtimeType}');
  print(response2);
}
