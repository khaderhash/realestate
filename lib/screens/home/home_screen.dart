import 'package:flutter/material.dart';
import 'package:realestate/screens/auth/auth_screen.dart';
import 'package:realestate/screens/properties/property_detail_screen.dart';
import 'package:realestate/screens/categories/categories_screen.dart';
import 'package:realestate/screens/favorites/favorites_screen.dart';
import 'package:realestate/screens/profile/profile_screen.dart';
import 'package:realestate/services/auth_service.dart';
import 'package:realestate/models/category.dart';
import 'package:realestate/services/category_service.dart';
import 'package:realestate/models/property.dart';
import 'package:realestate/services/property_service.dart';
import 'package:realestate/theme/app_theme.dart';

import '../../services/favorite_service.dart';
import '../categories/properties_by_category_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();
  final FavoriteService _favoriteService = FavoriteService();
  final CategoryService _categoryService = CategoryService();
  final PropertyService _propertyService = PropertyService();

  late Future<List<Category>> _categoriesFuture;
  late Future<List<Property>> _propertiesFuture;

  List<Property> _allProperties = [];
  List<Property> _filteredProperties = [];
  String _searchQuery = '';
  String _selectedPropertyType = 'all';

  Set<int> _favoritePropertyIds = {};

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _categoryService.getAllCategories();
    _propertiesFuture = _propertyService.getAllProperties();
    _loadProperties();
    _loadFavorites();
  }

  void _loadFavorites() async {
    try {
      final favorites = await _favoriteService.getFavorites();
      setState(() {
        _favoritePropertyIds = favorites.map((p) => p.id).toSet();
      });
    } catch (e) {
      print("خطأ في تحميل المفضلة: $e");
    }
  }

  void _loadProperties() async {
    final properties = await _propertyService.getAllProperties();
    setState(() {
      _allProperties = properties;
      _filteredProperties = properties;
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _pageController.jumpToPage(index);
    });
  }

  void _filterProperties() {
    List<Property> temp = _allProperties;

    if (_selectedPropertyType != 'all') {
      temp = temp.where((p) => p.type == _selectedPropertyType).toList();
    }

    if (_searchQuery.isNotEmpty) {
      temp = temp
          .where(
            (p) => p.title.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    setState(() {
      _filteredProperties = temp;
    });
  }

  void _toggleFavorite(Property property) async {
    if (_favoritePropertyIds.contains(property.id)) {
      final result = await _favoriteService.deleteFavorite(property.id);
      if (result['success']) {
        setState(() {
          _favoritePropertyIds.remove(property.id);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'تمت الإزالة من المفضلة'),
            ),
          );
        }
      }
    } else {
      final result = await _favoriteService.addFavorite(property.id);
      if (result['success']) {
        setState(() {
          _favoritePropertyIds.add(property.id);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'تمت الإضافة إلى المفضلة'),
            ),
          );
        }
      }
    }
  }

  AppBar _buildAppBar() {
    switch (_selectedIndex) {
      case 0:
        return AppBar(
          title: const Text('الصفحة الرئيسية'),
          backgroundColor: AppTheme.primaryBlue,
        );
      case 1:
        return AppBar(
          title: const Text('الفئات'),
          backgroundColor: AppTheme.primaryBlue,
        );
      case 2:
        return AppBar(
          title: const Text('عقاراتي المفضلة'),
          backgroundColor: AppTheme.primaryBlue,
        );
      case 3:
        return AppBar(
          title: const Text('الملف الشخصي'),
          backgroundColor: AppTheme.primaryBlue,
        );
      default:
        return AppBar(title: const Text('تطبيق العقارات'));
    }
  }

  Widget _buildLogoutButton() {
    return IconButton(icon: const Icon(Icons.logout), onPressed: _handleLogout);
  }

  void _handleLogout() async {
    final bool? confirmLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'تسجيل الخروج',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryBlue,
          ),
        ),
        content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );

    if (confirmLogout == true) {
      final AuthService auth = AuthService();
      final result = await auth.logout();
      if (result['success'] && context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AuthScreen()),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(result['message'])));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _selectedIndex = index),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'ابحث عن عقار...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.0),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.0),
                      borderSide: const BorderSide(
                        color: AppTheme.accentBlue,
                        width: 2.0,
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    _searchQuery = value;
                    _filterProperties();
                  },
                ),
                const SizedBox(height: 20),

                const Text(
                  'التصنيفات',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                FutureBuilder<List<Category>>(
                  future: _categoriesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryBlue,
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text('خطأ في جلب الفئات: ${snapshot.error}'),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('لا توجد فئات.'));
                    } else {
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 10.0,
                              mainAxisSpacing: 10.0,
                              childAspectRatio: 1.0,
                            ),
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final category = snapshot.data![index];
                          final colors = [
                            Colors.amber.shade100,
                            Colors.blue.shade100,
                            Colors.purple.shade100,
                            Colors.green.shade100,
                            Colors.orange.shade100,
                            Colors.red.shade100,
                          ];
                          final color = colors[index % colors.length];

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      PropertiesByCategoryScreen(
                                        category: category,
                                      ),
                                ),
                              );
                            },
                            child: Card(
                              color: color,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15.0),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (category.icon != null &&
                                      category.icon!.isNotEmpty)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(50.0),
                                      child: Image.network(
                                        category.icon!,
                                        height: 50,
                                        width: 50,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Icon(
                                                  Icons.category,
                                                  size: 50,
                                                  color: AppTheme.darkBlue,
                                                ),
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.category,
                                      size: 50,
                                      color: AppTheme.darkBlue,
                                    ),
                                  const SizedBox(height: 5),
                                  Text(
                                    category.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.darkBlue,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }
                  },
                ),
                const SizedBox(height: 20),

                const Text(
                  'عقارات متوفرة',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    FilterChip(
                      label: const Text('الكل'),
                      selected: _selectedPropertyType == 'all',
                      onSelected: (selected) {
                        _selectedPropertyType = 'all';
                        _filterProperties();
                      },
                      selectedColor: AppTheme.primaryBlue,
                      labelStyle: TextStyle(
                        color: _selectedPropertyType == 'all'
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    FilterChip(
                      label: const Text('للبيع'),
                      selected: _selectedPropertyType == 'for_sale',
                      onSelected: (selected) {
                        _selectedPropertyType = 'for_sale';
                        _filterProperties();
                      },
                      selectedColor: AppTheme.primaryBlue,
                      labelStyle: TextStyle(
                        color: _selectedPropertyType == 'for_sale'
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    FilterChip(
                      label: const Text('للإيجار'),
                      selected: _selectedPropertyType == 'for_rent',
                      onSelected: (selected) {
                        _selectedPropertyType = 'for_rent';
                        _filterProperties();
                      },
                      selectedColor: AppTheme.primaryBlue,
                      labelStyle: TextStyle(
                        color: _selectedPropertyType == 'for_rent'
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _filteredProperties.length,
                  itemBuilder: (context, index) {
                    final property = _filteredProperties[index];
                    final isFavorite = _favoritePropertyIds.contains(
                      property.id,
                    );

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16.0),
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PropertyDetailScreen(property: property),
                            ),
                          );
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(15.0),
                              ),
                              child: property.images.isNotEmpty
                                  ? Image.network(
                                      property.images.first.path,
                                      height: 120,
                                      width: 120,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Image.asset(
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                          ? 'للبيع'
                                          : 'للإيجار',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: property.type == 'for_sale'
                                            ? AppTheme.primaryBlue
                                            : Colors.orange,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: IconButton(
                                        icon: Icon(
                                          isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: isFavorite
                                              ? Colors.red
                                              : Colors.grey,
                                        ),
                                        onPressed: () =>
                                            _toggleFavorite(property),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const CategoriesScreen(),
          const FavoritesScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'الفئات'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'المفضلة'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'حسابي'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
