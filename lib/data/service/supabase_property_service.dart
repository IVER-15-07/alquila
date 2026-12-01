// lib/data/service/supabase_property_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabasePropertyService {
  SupabasePropertyService(this._client);

  final SupabaseClient _client;

  static const String _baseSelect = '''
    *,
    operation_types(name),
    property_types(name),
    property_photos(url, sort_order, is_cover)
  ''';

  Future<List<Map<String, dynamic>>> fetchAvailableProperties() async {
    final response = await _client
        .from('properties')
        .select(_baseSelect)
        .eq('status', 'available')
        .eq('verification_status', 'approved')
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> fetchPropertiesByAgent(
    String agentId,
  ) async {
    final response = await _client
        .from('properties')
        .select(_baseSelect)
        .eq('agent_id', agentId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> insertProperty(
    Map<String, dynamic> payload,
  ) async {
    return await _client
        .from('properties')
        .insert(payload)
        .select(_baseSelect)
        .single();
  }

  Future<void> deleteProperty(String propertyId) async {
    await _client.from('properties').delete().eq('id', propertyId);
  }

  Future<List<Map<String, dynamic>>> fetchOperationTypes() async {
    final res = await _client
        .from('operation_types')
        .select('id, name')
        .eq('is_active', true);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<List<Map<String, dynamic>>> fetchPropertyTypes() async {
    final res = await _client
        .from('property_types')
        .select('id, name')
        .eq('is_active', true);
    return List<Map<String, dynamic>>.from(res);
  }
}