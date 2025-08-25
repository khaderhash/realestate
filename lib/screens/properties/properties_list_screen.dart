import 'package:flutter/material.dart';
import 'package:realestate/models/property.dart';
import 'package:realestate/services/property_service.dart';
import 'package:realestate/screens/properties/property_detail_screen.dart';
import 'package:realestate/theme/app_theme.dart';
import 'package:realestate/services/favorite_service.dart';

class PropertiesListScreen extends StatefulWidget {
  const PropertiesListScreen({super.key});

  @override
  State<PropertiesListScreen> createState() => _PropertiesListScreenState();
}

class _PropertiesListScreenState extends State<PropertiesListScreen> {
  late Future<List<Property>> _propertiesFuture;
  final PropertyService _propertyService = PropertyService();
  final FavoriteService _favoriteService = FavoriteService();
  Set<int> _favoritedPropertyIds = {};
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPropertiesAndFavorites();
  }

  Future<void> _loadPropertiesAndFavorites() async {
    setState(() {
      _errorMessage = null;
    });
    try {
      final properties = await _propertyService.getAllProperties();
      final favorites = await _favoriteService.getFavorites();

      setState(() {
        _propertiesFuture = Future.value(properties);
        _favoritedPropertyIds = favorites.map((p) => p.id).toSet();
        print(
          'DEBUG: [load] Loaded initial favorite IDs: $_favoritedPropertyIds',
        );
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load data: $e';
        _propertiesFuture = Future.value([]);
      });
      print('ERROR: [load] Exception loading properties and favorites: $e');
    }
  }

  Future<void> _toggleFavoriteStatusForListItem(int propertyId) async {
    final bool isCurrentlyFavorite = _favoritedPropertyIds.contains(propertyId);
    print(
      'DEBUG: [toggle] Toggling favorite for property $propertyId. Currently favorite: $isCurrentlyFavorite',
    );

    setState(() {
      if (isCurrentlyFavorite) {
        _favoritedPropertyIds.remove(propertyId);
      } else {
        _favoritedPropertyIds.add(propertyId);
      }
      print(
        'DEBUG: [toggle] After optimistic UI update, _favoritedPropertyIds: $_favoritedPropertyIds',
      );
    });

    try {
      Map<String, dynamic> result;
      if (isCurrentlyFavorite) {
        result = await _favoriteService.deleteFavorite(propertyId);
      } else {
        result = await _favoriteService.addFavorite(propertyId);
      }

      print(
        'DEBUG: [toggle] API Response for list item favorite toggle: $result',
      );

      if (!result['success']) {
        setState(() {
          if (isCurrentlyFavorite) {
            _favoritedPropertyIds.add(propertyId);
          } else {
            _favoritedPropertyIds.remove(propertyId);
          }
          print(
            'DEBUG: [toggle] API failed, reverting _favoritedPropertyIds: $_favoritedPropertyIds',
          );
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ??
                    'Favorite operation failed. Please try again.',
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ?? 'Favorite operation successful!',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          if (isCurrentlyFavorite) {
            _favoritedPropertyIds.add(propertyId);
          } else {
            _favoritedPropertyIds.remove(propertyId);
          }
          print(
            'DEBUG: [toggle] Exception caught, reverting _favoritedPropertyIds: $_favoritedPropertyIds',
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Favorite operation failed due to an error: $e'),
          ),
        );
      }
      print('ERROR: [toggle] Exception during list item favorite toggle: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Apartment Properties')),
      body: _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _loadPropertiesAndFavorites,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : FutureBuilder<List<Property>>(
              future: _propertiesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryBlue,
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No properties to display.'));
                } else {
                  return ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      final property = snapshot.data![index];
                      final bool isFavorite = _favoritedPropertyIds.contains(
                        property.id,
                      );
                      print(
                        'DEBUG: [build] Building item ${property.id}. isFavorite: $isFavorite',
                      );

                      return Card(
                        key: ValueKey(property.id),
                        margin: const EdgeInsets.only(bottom: 16.0),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                        child: InkWell(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    PropertyDetailScreen(property: property),
                              ),
                            );
                            _loadPropertiesAndFavorites();
                          },
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.horizontal(
                                    right: Radius.circular(15.0),
                                  ),
                                  child: property.images.isNotEmpty
                                      ? Image.network(
                                          property.images.first.path,
                                          height: 120,
                                          width: 120,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Image.asset(
                                                    'assets/placeholder.png',
                                                    height: 120,
                                                    width: 120,
                                                    fit: BoxFit.cover,
                                                  ),
                                        )
                                      : Image.asset(
                                          'assets/placeholder.png',
                                          height: 120,
                                          width: 120,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          property.title,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          property.location,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${property.price} ${property.currency}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          property.type == 'for_sale'
                                              ? 'For Sale'
                                              : 'For Rent',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: property.type == 'for_sale'
                                                ? AppTheme.primaryBlue
                                                : Colors.orange,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.bottomLeft,
                                          child: IconButton(
                                            icon: Icon(
                                              isFavorite
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,
                                              color: isFavorite
                                                  ? Colors.red
                                                  : Colors.grey,
                                            ),
                                            onPressed: () {
                                              print(
                                                'DEBUG: [UI] IconButton onPressed triggered for property ${property.id}',
                                              );
                                              _toggleFavoriteStatusForListItem(
                                                property.id,
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
              },
            ),
    );
  }
}
