import 'package:flutter/material.dart';
import 'package:depd_mvvm_2025/model/model.dart';
import 'package:depd_mvvm_2025/data/response/api_response.dart';
import 'package:depd_mvvm_2025/data/response/status.dart';
import 'package:depd_mvvm_2025/repository/home_repository.dart';

// ViewModel untuk mengelola data dan state Home (provinsi, kota, ongkir domestik & internasional)
class HomeViewModel with ChangeNotifier {
  // Repository untuk akses API
  final _homeRepo = HomeRepository();

  // ==========================================
  // STATE: DOMESTIC
  // ==========================================

  // State daftar provinsi
  ApiResponse<List<Province>> provinceList = ApiResponse.notStarted();
  
  void setProvinceList(ApiResponse<List<Province>> response) {
    provinceList = response;
    notifyListeners();
  }

  // Ambil daftar provinsi
  Future getProvinceList() async {
    if (provinceList.status == Status.completed) return;
    setProvinceList(ApiResponse.loading());
    
    _homeRepo
        .fetchProvinceList()
        .then((value) {
          setProvinceList(ApiResponse.completed(value));
        })
        .onError((error, _) {
          setProvinceList(ApiResponse.error(error.toString()));
        });
  }

  // Cache kota per id provinsi agar tidak panggil API berulang
  final Map<int, List<City>> _cityCache = {};

  // State daftar kota asal
  ApiResponse<List<City>> cityOriginList = ApiResponse.notStarted();
  
  void setCityOriginList(ApiResponse<List<City>> response) {
    cityOriginList = response;
    notifyListeners();
  }

  // Ambil kota asal
  Future getCityOriginList(int provId) async {
    if (_cityCache.containsKey(provId)) {
      setCityOriginList(ApiResponse.completed(_cityCache[provId]!));
      return;
    }
    setCityOriginList(ApiResponse.loading());
    _homeRepo
        .fetchCityList(provId)
        .then((value) {
          _cityCache[provId] = value;
          setCityOriginList(ApiResponse.completed(value));
        })
        .onError((error, _) {
          setCityOriginList(ApiResponse.error(error.toString()));
        });
  }

  // State daftar kota tujuan
  ApiResponse<List<City>> cityDestinationList = ApiResponse.notStarted();
  
  void setCityDestinationList(ApiResponse<List<City>> response) {
    cityDestinationList = response;
    notifyListeners();
  }

  // Ambil kota tujuan
  Future getCityDestinationList(int provId) async {
    if (_cityCache.containsKey(provId)) {
      setCityDestinationList(ApiResponse.completed(_cityCache[provId]!));
      return;
    }
    setCityDestinationList(ApiResponse.loading());
    _homeRepo
        .fetchCityList(provId)
        .then((value) {
          _cityCache[provId] = value;
          setCityDestinationList(ApiResponse.completed(value));
        })
        .onError((error, _) {
          setCityDestinationList(ApiResponse.error(error.toString()));
        });
  }

  // State daftar biaya ongkir domestik
  ApiResponse<List<Costs>> costList = ApiResponse.notStarted();
  
  void setCostList(ApiResponse<List<Costs>> response) {
    costList = response;
    notifyListeners();
  }

  // ==========================================
  // STATE: INTERNATIONAL
  // ==========================================

  // State daftar Negara (International Destination)
  ApiResponse<List<Country>> countryList = ApiResponse.notStarted();

  void setCountryList(ApiResponse<List<Country>> response) {
    countryList = response;
    notifyListeners();
  }

  // Ambil daftar Negara
  Future getCountryList() async {
    if (countryList.status == Status.completed) return;
    
    setCountryList(ApiResponse.loading());
    _homeRepo.fetchCountryList()
        .then((value) {
          setCountryList(ApiResponse.completed(value));
        })
        .onError((error, _) {
          setCountryList(ApiResponse.error(error.toString()));
        });
  }

  // State daftar biaya ongkir Internasional
  ApiResponse<List<InternationalCost>> internationalCostList = ApiResponse.notStarted();

  void setInternationalCostList(ApiResponse<List<InternationalCost>> response) {
    internationalCostList = response;
    notifyListeners();
  }

  // ==========================================
  // ACTIONS (CALCULATE)
  // ==========================================

  // Flag loading umum
  bool isLoading = false;
  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  // Hitung biaya pengiriman DOMESTIK
  Future checkShipmentCost(
    String origin,
    String originType,
    String destination,
    String destinationType,
    int weight,
    String courier,
  ) async {
    setLoading(true);
    setCostList(ApiResponse.loading());
    _homeRepo
        .checkShipmentCost(
          origin,
          originType,
          destination,
          destinationType,
          weight,
          courier,
        )
        .then((value) {
          setCostList(ApiResponse.completed(value));
          setLoading(false);
        })
        .onError((error, _) {
          setCostList(ApiResponse.error(error.toString()));
          setLoading(false);
        });
  }

  // Hitung biaya pengiriman INTERNASIONAL
  Future checkInternationalShipmentCost(
    String originCityId,
    String destinationCountryId,
    int weight,
    String courier,
  ) async {
    setLoading(true);
    setInternationalCostList(ApiResponse.loading());
    
    _homeRepo
        .checkInternationalShipmentCost(
          originCityId,
          destinationCountryId,
          weight,
          courier,
        )
        .then((value) {
          setInternationalCostList(ApiResponse.completed(value));
          setLoading(false);
        })
        .onError((error, _) {
          setInternationalCostList(ApiResponse.error(error.toString()));
          setLoading(false);
        });
  }
}