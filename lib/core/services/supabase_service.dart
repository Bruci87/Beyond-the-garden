import 'package:supabase_flutter/supabase_flutter.dart';

/// Acesso genérico a uma linha de tabela no Supabase (leitura em tempo real e escrita parcial).
class SupabaseService {
  final SupabaseClient _client;

  SupabaseService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  /// Emite a linha sempre que ela muda (Supabase Realtime). `null` se não existir.
  Stream<Map<String, dynamic>?> streamRow(String table, String id) {
    return _client
        .from(table)
        .stream(primaryKey: ['id'])
        .eq('id', id)
        .map((rows) => rows.isEmpty ? null : rows.first);
  }

  Future<Map<String, dynamic>?> getRow(String table, String id) {
    return _client.from(table).select().eq('id', id).maybeSingle();
  }

  /// Atualiza só as colunas informadas.
  Future<void> updateRow(
    String table,
    String id,
    Map<String, dynamic> data,
  ) async {
    if (data.isEmpty) return;
    await _client.from(table).update(data).eq('id', id);
  }
}
