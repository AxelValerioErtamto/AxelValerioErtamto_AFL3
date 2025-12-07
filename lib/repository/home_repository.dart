import 'package:depd_mvvm_2025/data/network/network_api_service.dart';
import 'package:depd_mvvm_2025/model/model.dart';

class HomeRepository {
  final _apiServices = NetworkApiServices();

  // --- DOMESTIC ---

  Future<List<Province>> fetchProvinceList() async {
    final response = await _apiServices.getApiResponse('destination/province');
    
    // FIX: Using 'meta' and 'data' (Komerce Structure)
    final meta = response['meta'];
    if (meta == null || meta['status'] != 'success') {
      throw Exception("API Error: ${meta?['message'] ?? 'Unknown error'}");
    }
    
    final data = response['data'];
    if (data is! List) return [];
    return data.map((e) => Province.fromJson(e)).toList();
  }

  Future<List<City>> fetchCityList(var provId) async {
    final response = await _apiServices.getApiResponse('destination/city/$provId');
    
    final meta = response['meta'];
    if (meta == null || meta['status'] != 'success') {
       throw Exception("API Error: ${meta?['message'] ?? 'Unknown error'}");
    }

    final data = response['data'];
    if (data is! List) return [];
    return data.map((e) => City.fromJson(e)).toList();
  }

  Future<List<Costs>> checkShipmentCost(
    String origin, String originType, String destination, String destinationType, int weight, String courier,
  ) async {
    final response = await _apiServices.postApiResponse('calculate/district/domestic-cost', {
      "origin": origin,
      "destination": destination,
      "weight": weight.toString(),
      "courier": courier,
    });

    final meta = response['meta'];
    if (meta == null || meta['status'] != 'success') {
       throw Exception("API Error: ${meta?['message'] ?? 'Unknown error'}");
    }

    final data = response['data'];
    if (data is! List) return [];
    return data.map((e) => Costs.fromJson(e)).toList();
  }

  // --- INTERNATIONAL (REAL) ---

  Future<List<Country>> fetchCountryList(String query) async {
    // This sends 'destination/international-destination?search=...'
    final response = await _apiServices.getApiResponse('destination/international-destination?search=$query');

    final meta = response['meta'];
    if (meta == null || meta['status'] != 'success') {
       throw Exception("API Error: ${meta?['message'] ?? 'Unknown error'}");
    }

    final data = response['data'];
    if (data is! List) return [];
    return data.map((e) => Country.fromJson(e)).toList();
  }

  Future<List<InternationalCost>> checkInternationalShipmentCost(
    String originCityId, String destinationCountryId, int weight, String courier,
  ) async {
    final response = await _apiServices.postApiResponse('calculate/international-cost', {
      "origin": originCityId,
      "destination": destinationCountryId,
      "weight": weight.toString(),
      "courier": courier,
    });

    final meta = response['meta'];
    if (meta == null || meta['status'] != 'success') {
       throw Exception("API Error: ${meta?['message'] ?? 'Unknown error'}");
    }

    final data = response['data'];
    if (data is! List) return [];
    return data.map((e) => InternationalCost.fromJson(e)).toList();
  }
}