import 'package:supabase_flutter/supabase_flutter.dart';

class FavoriteService {
  final _client = Supabase.instance.client;

  String get _userId {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Please sign in first.');
    }

    return user.id;
  }

  Future<Set<String>> getFavoriteKeys() async {
    final rows = await _client
        .from('favorite_offers')
        .select('offer_key')
        .eq('user_id', _userId);

    return {for (final row in rows) row['offer_key'] as String};
  }

  Future<bool> isFavorite(String offerKey) async {
    final row = await _client
        .from('favorite_offers')
        .select('offer_key')
        .eq('user_id', _userId)
        .eq('offer_key', offerKey)
        .maybeSingle();

    return row != null;
  }

  Future<void> addFavorite(String offerKey) async {
    await _client.from('favorite_offers').insert({
      'user_id': _userId,
      'offer_key': offerKey,
    });
  }

  Future<void> removeFavorite(String offerKey) async {
    await _client
        .from('favorite_offers')
        .delete()
        .eq('user_id', _userId)
        .eq('offer_key', offerKey);
  }
}
