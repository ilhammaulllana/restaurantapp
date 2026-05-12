import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/restaurant.dart';
import '../models/restaurant_detail.dart';
import '../provider/restaurant_provider.dart';
import '../provider/database_provider.dart';
import '../utils/result_state.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final String restaurantId;

  const RestaurantDetailScreen({super.key, required this.restaurantId});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        Provider.of<RestaurantProvider>(context, listen: false).fetchRestaurantDetail(widget.restaurantId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Detail'),
        actions: [
          Consumer<DatabaseProvider>(
            builder: (context, dbProvider, child) {
              return FutureBuilder<bool>(
                future: dbProvider.isFavorited(widget.restaurantId),
                builder: (context, snapshot) {
                  var isFavorited = snapshot.data ?? false;
                  return IconButton(
                    icon: Icon(
                      isFavorited ? Icons.favorite : Icons.favorite_border,
                      color: isFavorited ? Colors.red : null,
                    ),
                    onPressed: () {
                      final resProvider = Provider.of<RestaurantProvider>(context, listen: false);
                      final state = resProvider.detailState;
                      if (state is ResultStateSuccess<RestaurantDetailResponse>) {
                        if (isFavorited) {
                          dbProvider.removeFavorite(widget.restaurantId);
                        } else {
                          final data = state.data;
                          final restaurant = Restaurant(
                            id: data.restaurant.id,
                            name: data.restaurant.name,
                            description: data.restaurant.description,
                            pictureId: data.restaurant.pictureId,
                            city: data.restaurant.city,
                            rating: data.restaurant.rating,
                          );
                          dbProvider.addFavorite(restaurant);
                        }
                      }
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<RestaurantProvider>(
        builder: (context, provider, _) {
          final state = provider.detailState;

          return switch (state) {
            ResultStateLoading() => const Center(child: CircularProgressIndicator()),
            ResultStateError(error: final error) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Failed to load details.',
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
                      provider.fetchRestaurantDetail(widget.restaurantId);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            ResultStateSuccess(data: final data) => SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(
                      'https://restaurant-api.dicoding.dev/images/medium/${data.restaurant.pictureId}',
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const SizedBox(
                        height: 250,
                        child: Center(child: Icon(Icons.error, size: 50)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.restaurant.name,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text('${data.restaurant.city}, ${data.restaurant.address}'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text(data.restaurant.rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Description',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(data.restaurant.description),
                          const SizedBox(height: 16),
                          Text(
                            'Foods',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 120,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: data.restaurant.menus.foods.length,
                              itemBuilder: (context, index) {
                                final food = data.restaurant.menus.foods[index];
                                return Card(
                                  margin: const EdgeInsets.only(right: 12),
                                  child: Container(
                                    width: 100,
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.fastfood, size: 40, color: Colors.orange),
                                        const SizedBox(height: 8),
                                        Text(
                                          food.name,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Drinks',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 120,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: data.restaurant.menus.drinks.length,
                              itemBuilder: (context, index) {
                                final drink = data.restaurant.menus.drinks[index];
                                return Card(
                                  margin: const EdgeInsets.only(right: 12),
                                  child: Container(
                                    width: 100,
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.local_drink, size: 40, color: Colors.blue),
                                        const SizedBox(height: 8),
                                        Text(
                                          drink.name,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            _ => const Center(child: Text('Unknown State')),
          };
        },
      ),
    );
  }
}
