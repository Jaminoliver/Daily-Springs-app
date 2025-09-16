import '../models/memory_verse.dart';
import '../models/daily_declaration.dart';
import '../models/sermon.dart';
import '../models/hymn.dart';
import '../models/favorite.dart';
import 'supabase_service.dart';

class ContentService {
  // Memory Verses
  static Future<MemoryVerse?> getMemoryVerseForDate(DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final response = await SupabaseService.memoryVerses
          .select()
          .eq('date', dateStr)
          .single();

      return MemoryVerse.fromJson(response);
    } catch (e) {
      print('Error fetching memory verse: $e');
      return null;
    }
  }

  static Future<List<MemoryVerse>> getMemoryVersesForMonth(
      int year, int month) async {
    try {
      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 0);

      final startDateStr = startDate.toIso8601String().split('T')[0];
      final endDateStr = endDate.toIso8601String().split('T')[0];

      final response = await SupabaseService.memoryVerses
          .select()
          .gte('date', startDateStr)
          .lte('date', endDateStr)
          .order('date');

      return (response as List)
          .map((json) => MemoryVerse.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching memory verses for month: $e');
      return [];
    }
  }

  // Daily Declarations
  static Future<DailyDeclaration?> getDailyDeclarationForYear(int year) async {
    try {
      final response = await SupabaseService.dailyDeclarations
          .select()
          .eq('year', year)
          .single();

      return DailyDeclaration.fromJson(response);
    } catch (e) {
      print('Error fetching daily declaration: $e');
      return null;
    }
  }

  // Sermons
  static Future<Sermon?> getSermonForDate(DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final response =
          await SupabaseService.sermons.select().eq('date', dateStr).single();

      return Sermon.fromJson(response);
    } catch (e) {
      print('Error fetching sermon: $e');
      return null;
    }
  }

  static Future<List<Sermon>> getSermonsForMonth(int year, int month) async {
    try {
      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 0);

      final startDateStr = startDate.toIso8601String().split('T')[0];
      final endDateStr = endDate.toIso8601String().split('T')[0];

      final response = await SupabaseService.sermons
          .select()
          .gte('date', startDateStr)
          .lte('date', endDateStr)
          .order('date', ascending: false);

      return (response as List).map((json) => Sermon.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching sermons for month: $e');
      return [];
    }
  }

  // Hymns
  static Future<List<Hymn>> getAllHymns() async {
    try {
      final response =
          await SupabaseService.hymns.select().order('hymn_number');

      return (response as List).map((json) => Hymn.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching hymns: $e');
      return [];
    }
  }

  static Future<List<Hymn>> searchHymns(String query) async {
    try {
      final response = await SupabaseService.hymns
          .select()
          .or('title.ilike.%$query%,author.ilike.%$query%')
          .order('hymn_number');

      return (response as List).map((json) => Hymn.fromJson(json)).toList();
    } catch (e) {
      print('Error searching hymns: $e');
      return [];
    }
  }

  static Future<Hymn?> getHymnWithVerses(String hymnId) async {
    try {
      final response = await SupabaseService.hymns
          .select('*, hymn_verses(*)')
          .eq('id', hymnId)
          .single();

      return Hymn.fromJson(response);
    } catch (e) {
      print('Error fetching hymn with verses: $e');
      return null;
    }
  }

  // Favorites
  static Future<List<Favorite>> getUserFavorites(String userId) async {
    try {
      final response = await SupabaseService.favorites
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List).map((json) => Favorite.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching favorites: $e');
      return [];
    }
  }

  static Future<bool> addToFavorites({
    required String userId,
    required String itemType,
    required String itemId,
  }) async {
    try {
      await SupabaseService.favorites.insert({
        'user_id': userId,
        'item_type': itemType,
        'item_id': itemId,
      });
      return true;
    } catch (e) {
      print('Error adding to favorites: $e');
      return false;
    }
  }

  static Future<bool> removeFromFavorites({
    required String userId,
    required String itemType,
    required String itemId,
  }) async {
    try {
      await SupabaseService.favorites
          .delete()
          .eq('user_id', userId)
          .eq('item_type', itemType)
          .eq('item_id', itemId);
      return true;
    } catch (e) {
      print('Error removing from favorites: $e');
      return false;
    }
  }

  static Future<bool> isFavorite({
    required String userId,
    required String itemType,
    required String itemId,
  }) async {
    try {
      final response = await SupabaseService.favorites
          .select()
          .eq('user_id', userId)
          .eq('item_type', itemType)
          .eq('item_id', itemId);

      return response.isNotEmpty;
    } catch (e) {
      print('Error checking favorite status: $e');
      return false;
    }
  }
}
