import 'package:flutter/material.dart';
import 'package:depd_mvvm_2025/model/model.dart';
import 'package:depd_mvvm_2025/data/response/api_response.dart';
import 'package:depd_mvvm_2025/data/response/status.dart';
import 'package:depd_mvvm_2025/repository/home_repository.dart';

class HomeViewModel with ChangeNotifier {
  final _homeRepo = HomeRepository();

  // --- PROVINCE ---
  ApiResponse<List<Province>> provinceList = ApiResponse.notStarted();
  void setProvinceList(ApiResponse<List<Province>> response) {
    provinceList = response;
    notifyListeners();
  }
  Future getProvinceList() async {
    if (provinceList.status == Status.completed) return;
    setProvinceList(ApiResponse.loading());
    _homeRepo.fetchProvinceList().then((value) {
      setProvinceList(ApiResponse.completed(value));
    }).onError((error, _) {
      setProvinceList(ApiResponse.error(error.toString()));
    });
  }

  // --- CITY ---
  final Map<int, List<City>> _cityCache = {};
  
  // Origin
  ApiResponse<List<City>> cityOriginList = ApiResponse.notStarted();
  void setCityOriginList(ApiResponse<List<City>> response) {
    cityOriginList = response;
    notifyListeners();
  }
  Future getCityOriginList(int provId) async {
    if (_cityCache.containsKey(provId)) {
      setCityOriginList(ApiResponse.completed(_cityCache[provId]!));
      return;
    }
    setCityOriginList(ApiResponse.loading());
    _homeRepo.fetchCityList(provId).then((value) {
      _cityCache[provId] = value;
      setCityOriginList(ApiResponse.completed(value));
    }).onError((error, _) {
      setCityOriginList(ApiResponse.error(error.toString()));
    });
  }

  // Destination (Domestic)
  ApiResponse<List<City>> cityDestinationList = ApiResponse.notStarted();
  void setCityDestinationList(ApiResponse<List<City>> response) {
    cityDestinationList = response;
    notifyListeners();
  }
  Future getCityDestinationList(int provId) async {
    if (_cityCache.containsKey(provId)) {
      setCityDestinationList(ApiResponse.completed(_cityCache[provId]!));
      return;
    }
    setCityDestinationList(ApiResponse.loading());
    _homeRepo.fetchCityList(provId).then((value) {
      _cityCache[provId] = value;
      setCityDestinationList(ApiResponse.completed(value));
    }).onError((error, _) {
      setCityDestinationList(ApiResponse.error(error.toString()));
    });
  }

  // --- DOMESTIC COST ---
  ApiResponse<List<Costs>> costList = ApiResponse.notStarted();
  void setCostList(ApiResponse<List<Costs>> response) {
    costList = response;
    notifyListeners();
  }

  // --- INTERNATIONAL ---
  
  // Country List
  ApiResponse<List<Country>> countryList = ApiResponse.notStarted();
  void setCountryList(ApiResponse<List<Country>> response) {
    countryList = response;
    notifyListeners();
  }
  Future getCountryList(String query) async {
    setCountryList(ApiResponse.loading()); // Always load for search
    _homeRepo.fetchCountryList(query).then((value) {
      setCountryList(ApiResponse.completed(value));
    }).onError((error, _) {
      setCountryList(ApiResponse.error(error.toString()));
    });
  }

  // International Cost
  ApiResponse<List<InternationalCost>> internationalCostList = ApiResponse.notStarted();
  void setInternationalCostList(ApiResponse<List<InternationalCost>> response) {
    internationalCostList = response;
    notifyListeners();
  }
  Future checkInternationalShipmentCost(String origin, String dest, int weight, String courier) async {
    setLoading(true);
    setInternationalCostList(ApiResponse.loading());
    _homeRepo.checkInternationalShipmentCost(origin, dest, weight, courier).then((value) {
      setInternationalCostList(ApiResponse.completed(value));
      setLoading(false);
    }).onError((error, _) {
      setInternationalCostList(ApiResponse.error(error.toString()));
      setLoading(false);
    });
  }

  bool isLoading = false;
  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
  Future checkShipmentCost(String origin, String type1, String dest, String type2, int weight, String courier) async {
    setLoading(true);
    setCostList(ApiResponse.loading());
    _homeRepo.checkShipmentCost(origin, type1, dest, type2, weight, courier).then((value) {
      setCostList(ApiResponse.completed(value));
      setLoading(false);
    }).onError((error, _) {
      setCostList(ApiResponse.error(error.toString()));
      setLoading(false);
    });
  }
}