import 'package:supabase_flutter/supabase_flutter.dart';

class DynamicContentTranslationService {
  const DynamicContentTranslationService({required SupabaseClient client})
    : _client = client;

  final SupabaseClient _client;

  Future<void> translateRecord({
    required String table,
    required String id,
    bool force = true,
  }) async {
    try {
      await _client.functions.invoke(
        'translate-dynamic-content',
        body: {'mode': 'record', 'table': table, 'id': id, 'force': force},
      );
    } catch (_) {
      return;
    }
  }
}
