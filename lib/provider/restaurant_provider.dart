import 'package:flutter/material.dart';
import '../data/api/api_service.dart';
import '../models/restaurant.dart';
import '../models/restaurant_detail.dart';
import '../utils/result_state.dart';

class RestaurantProvider extends ChangeNotifier {
  final ApiService apiService;

  RestaurantProvider({required this.apiService}) {
    fetchAllRestaurants();
  }

  ResultState<RestaurantResponse> _listState = ResultStateInitial();
  ResultState<RestaurantResponse> get listState => _listState;

  ResultState<RestaurantDetailResponse> _detailState = ResultStateInitial();
  ResultState<RestaurantDetailResponse> get detailState => _detailState;

  Future<void> fetchAllRestaurants() async {
    _listState = ResultStateLoading();
    notifyListeners();
    try {
      final response = await apiService.getRestaurants();
      if (response.restaurants.isEmpty) {
        _listState = ResultStateError('No Data');
      } else {
        _listState = ResultStateSuccess(response);
      }
    } catch (e) {
      _listState = ResultStateError('Failed to load restaurants: $e');
    }
    notifyListeners();
  }

  Future<void> fetchRestaurantDetail(String id) async {
    _detailState = ResultStateLoading();
    notifyListeners();
    try {
      final response = await apiService.getRestaurantDetail(id);
      _detailState = ResultStateSuccess(response);
    } catch (e) {
      _detailState = ResultStateError('Failed to load restaurant detail: $e');
    }
    notifyListeners();
  }
}
