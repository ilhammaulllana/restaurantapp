import 'package:flutter/material.dart';
import '../data/api/api_service.dart';
import '../models/restaurant_search.dart';
import '../utils/result_state.dart';

class SearchProvider extends ChangeNotifier {
  final ApiService apiService;

  SearchProvider({required this.apiService});

  ResultState<RestaurantSearchResponse> _state = ResultStateInitial();
  ResultState<RestaurantSearchResponse> get state => _state;

  Future<void> searchRestaurants(String query) async {
    if (query.isEmpty) {
      _state = ResultStateInitial();
      notifyListeners();
      return;
    }

    _state = ResultStateLoading();
    notifyListeners();

    try {
      final response = await apiService.searchRestaurants(query);
      if (response.restaurants.isEmpty) {
        _state = ResultStateError('No restaurants found for "$query".');
      } else {
        _state = ResultStateSuccess(response);
      }
    } catch (e) {
      _state = ResultStateError('Failed to load search results. Please check your internet connection.');
    }
    notifyListeners();
  }
}
