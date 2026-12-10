import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/db_keys.dart';

/// Acesso genérico a linhas identificadas por `id` no Supabase.
class SupabaseService {
  final SupabaseClient _client;

  SupabaseService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  /// Emite a linha sempre que ela mudar (Realtime). Emite `null` se não existir.
  Stream<Map<String, dynamic>?> streamRow(String table, String id) {
    return _client
        .from(table)
        .stream(primaryKey: [DbKeys.id])
        .eq(DbKeys.id, id)
        .map((rows) => rows.isEmpty ? null : rows.first);
  }

  Future<Map<String, dynamic>?> getRow(String table, String id) {
    return _client.from(table).select().eq(DbKeys.id, id).maybeSingle();
  }

  Future<void> updateRow(
    String table,
    String id,
    Map<String, dynamic> data,
  ) async {
    if (data.isEmpty) return;
    await _client.from(table).update(data).eq(DbKeys.id, id);
  }
}
