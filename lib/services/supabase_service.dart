import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String _supabaseUrl = 'https://epppqzdtezqfcrajaawl.supabase.co';
  static const String _supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVwcHBxemR0ZXpxZmNyYWphYXdsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc5NjE3MDAsImV4cCI6MjA3MzUzNzcwMH0.f0HUaBq4tNqlJgJAozH5jMUcbRUHlZD0v8Goz711FOU';

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    );
  }

  // Auth helpers
  static User? get currentUser => client.auth.currentUser;
  static bool get isAuthenticated => currentUser != null;

  // Database helpers
  static SupabaseQueryBuilder get memoryVerses => client.from('memory_verses');
  static SupabaseQueryBuilder get dailyDeclarations =>
      client.from('daily_declarations');
  static SupabaseQueryBuilder get sermons => client.from('sermons');
  static SupabaseQueryBuilder get hymns => client.from('hymns');
  static SupabaseQueryBuilder get hymnVerses => client.from('hymn_verses');
  static SupabaseQueryBuilder get favorites => client.from('favorites');
  static SupabaseQueryBuilder get users => client.from('users');

  // Sign in with email and password
  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Sign up with email and password
  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
  }

  // Sign out
  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  // Reset password
  static Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }
}
