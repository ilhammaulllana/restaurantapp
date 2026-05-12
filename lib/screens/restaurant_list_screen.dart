import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/restaurant.dart';
import '../provider/restaurant_provider.dart';
import '../provider/preferences_provider.dart';
import '../provider/search_provider.dart';
import '../utils/result_state.dart';
import 'restaurant_detail_screen.dart';
import 'favorite_list_screen.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key});

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Consumer<PreferencesProvider>(
          builder: (context, provider, child) {
            return IconButton(
              icon: Icon(provider.isDarkTheme ? Icons.dark_mode : Icons.light_mode),
              onPressed: () {
                provider.enableDarkTheme(!provider.isDarkTheme);
              },
            );
          },
        ),
        title: const Text('Restaurant App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FavoriteListScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search restaurants...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          Provider.of<SearchProvider>(context, listen: false).searchRestaurants('');
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {});
                if (value.isNotEmpty) {
                  Provider.of<SearchProvider>(context, listen: false).searchRestaurants(value);
                } else {
                  Provider.of<SearchProvider>(context, listen: false).searchRestaurants('');
                }
              },
            ),
          ),
          Expanded(
            child: _searchController.text.isNotEmpty
                ? _buildSearchResults()
                : _buildRestaurantList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return Consumer<SearchProvider>(
      builder: (context, provider, _) {
        final state = provider.state;
        return switch (state) {
          ResultStateInitial() => const Center(child: Text('Type a keyword to search.')),
          ResultStateLoading() => const Center(child: CircularProgressIndicator()),
          ResultStateError(error: final error) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(error.contains('internet') ? Icons.wifi_off : Icons.search_off, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ResultStateSuccess(data: final data) => _buildList(data.restaurants),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }

  Widget _buildRestaurantList() {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, _) {
        final state = provider.listState;
        return switch (state) {
          ResultStateLoading() => const Center(child: CircularProgressIndicator()),
          ResultStateError(error: final error) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Failed to load data from the internet.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      provider.fetchAllRestaurants();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ResultStateSuccess(data: final data) => _buildList(data.restaurants),
          _ => const Center(child: Text('Unknown State')),
        };
      },
    );
  }

  Widget _buildList(List<Restaurant> restaurants) {
    if (restaurants.isEmpty) {
      return const Center(child: Text('No restaurants found.'));
    }
    
    return ListView.builder(
      itemCount: restaurants.length,
      itemBuilder: (context, index) {
        final restaurant = restaurants[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            contentPadding: const EdgeInsets.all(8),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                'https://restaurant-api.dicoding.dev/images/small/${restaurant.pictureId}',
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
              ),
            ),
            title: Text(restaurant.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_city, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(restaurant.city),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(restaurant.rating.toString()),
                  ],
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RestaurantDetailScreen(restaurantId: restaurant.id),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
