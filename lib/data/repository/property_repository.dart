// lib/data/repository/property_repository.dart
import '../models/property_model.dart';
import '../service/supabase_property_service.dart';

class PropertyRepository {
  PropertyRepository(this._service);

  final SupabasePropertyService _service;

  Future<List<PropertyModel>> getPublicProperties() async {
    final rows = await _service.fetchAvailableProperties();
    return rows.map(PropertyModel.fromJson).toList();
  }

  Future<List<PropertyModel>> getAgentProperties(String agentId) async {
    final rows = await _service.fetchPropertiesByAgent(agentId);
    return rows.map(PropertyModel.fromJson).toList();
  }

  Future<PropertyModel> createProperty(PropertyModel property) async {
    final created = await _service.insertProperty(property.toInsertJson());
    return PropertyModel.fromJson(created);
  }

  Future<void> removeProperty(String propertyId) {
    return _service.deleteProperty(propertyId);
  }

  Future<List<Map<String, dynamic>>> getOperationTypes() {
    return _service.fetchOperationTypes();
  }

  Future<List<Map<String, dynamic>>> getPropertyTypes() {
    return _service.fetchPropertyTypes();
  }
}