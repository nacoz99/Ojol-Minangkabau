import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String url =
      'https://zaiqewvekshgdgaxfgrw.supabase.co';

  static const String publishableKey =
      'sb_publishable_VPjEHGiUHDRftGY0y-Krlg_tTdQUo10';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: url,
      anonKey: publishableKey,
    );
  }
}
