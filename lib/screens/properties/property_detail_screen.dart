import 'package:flutter/material.dart';
import 'package:realestate/models/property.dart';
import 'package:realestate/models/rating.dart';
import 'package:realestate/services/favorite_service.dart';
import 'package:realestate/services/rating_service.dart';
import 'package:carousel_slider/carousel_slider.dart' as cs;
import 'package:realestate/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class PropertyDetailScreen extends StatefulWidget {
  final Property property;
  const PropertyDetailScreen({super.key, required this.property});

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  final FavoriteService _favoriteService = FavoriteService();
  final RatingService _ratingService = RatingService();
  bool _isFavorite = false;
  double _myRating = 0.0;
  final TextEditingController _ratingCommentController =
      TextEditingController();
  late Future<List<Rating>> _ratingsFuture;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
    _ratingsFuture = _ratingService.getPropertyRatings(widget.property.id);
  }

  Future<void> _openWhatsApp() async {
    const phone = "09999999999";
    final Uri whatsappUrl = Uri.parse("https://wa.me/$phone");

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("لا يمكن فتح واتساب")));
    }
  }

  Future<void> _checkIfFavorite() async {
    try {
      final favorites = await _favoriteService.getFavorites();
      setState(() {
        _isFavorite = favorites.any((fav) => fav.id == widget.property.id);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('فشل التحقق من المفضلة: $e')));
      }
    }
  }

  Future<void> _toggleFavorite() async {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    try {
      Map<String, dynamic> result;
      if (_isFavorite) {
        result = await _favoriteService.addFavorite(widget.property.id);
      } else {
        result = await _favoriteService.deleteFavorite(widget.property.id);
      }
      if (!result['success'] && mounted) {
        setState(() {
          _isFavorite = !_isFavorite;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(result['message'] ?? 'حدث خطأ')));
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'تم بنجاح')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isFavorite = !_isFavorite;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('فشل العملية: $e')));
      }
    }
  }

  void _showRatingDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('أضف تقييمك'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < _myRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () {
                      setState(() {
                        _myRating = (index + 1).toDouble();
                      });
                      Navigator.of(context).pop();
                      _showRatingDialog();
                    },
                  );
                }),
              ),
              const SizedBox(height: 10),
              Text('تقييمك: ${_myRating.toInt()} نجوم'),
              const SizedBox(height: 10),
              TextField(
                controller: _ratingCommentController,
                decoration: const InputDecoration(
                  labelText: 'تعليق (اختياري)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_myRating > 0) {
                  try {
                    final result = await _ratingService.createRating(
                      widget.property.id,
                      _myRating.toInt(),
                      comment: _ratingCommentController.text,
                    );
                    if (result['success'] && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            result['message'] ?? 'تم إضافة التقييم بنجاح!',
                          ),
                        ),
                      );
                      setState(() {
                        _ratingsFuture = _ratingService.getPropertyRatings(
                          widget.property.id,
                        );
                        _myRating = 0.0;
                        _ratingCommentController.clear();
                      });
                      Navigator.of(context).pop();
                    } else if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            result['message'] ?? 'فشل إضافة التقييم',
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('خطأ في إضافة التقييم: $e')),
                      );
                    }
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('الرجاء اختيار عدد النجوم')),
                    );
                  }
                }
              },
              child: const Text('إرسال'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: Text(widget.property.title),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.property.images.isNotEmpty)
              cs.CarouselSlider(
                options: cs.CarouselOptions(
                  height: 250.0,
                  enlargeCenterPage: true,
                  autoPlay: true,
                  aspectRatio: 16 / 9,
                  autoPlayCurve: Curves.fastOutSlowIn,
                  enableInfiniteScroll: true,
                  autoPlayAnimationDuration: const Duration(milliseconds: 800),
                  viewportFraction: 1.0,
                ),
                items: widget.property.images.map((image) {
                  return Builder(
                    builder: (BuildContext context) {
                      return Image.network(
                        image.path,
                        fit: BoxFit.cover,
                        width: MediaQuery.of(context).size.width,
                        errorBuilder: (context, error, stackTrace) =>
                            Image.asset(
                              'assets/placeholder.png',
                              fit: BoxFit.cover,
                              width: MediaQuery.of(context).size.width,
                            ),
                      );
                    },
                  );
                }).toList(),
              )
            else
              Image.asset(
                'assets/placeholder.png',
                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.property.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 20,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          widget.property.location,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${widget.property.price} ${widget.property.currency}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      ...List.generate(5, (index) {
                        return Icon(
                          index < widget.property.averageRating.floor()
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 24,
                        );
                      }),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.property.averageRating.toStringAsFixed(1)} من 5',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'الوصف:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.property.description,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        label: Text(
                          widget.property.type == 'for_sale'
                              ? 'للبيع'
                              : 'للإيجار',
                        ),
                        backgroundColor: widget.property.type == 'for_sale'
                            ? AppTheme.accentBlue.withOpacity(0.2)
                            : Colors.orange.shade100,
                        labelStyle: TextStyle(
                          color: widget.property.type == 'for_sale'
                              ? AppTheme.primaryBlue
                              : Colors.orange.shade900,
                        ),
                      ),
                      Chip(
                        label: Text(widget.property.category.name),
                        backgroundColor: AppTheme.primaryBlue.withOpacity(0.2),
                        labelStyle: const TextStyle(
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _showRatingDialog,
                    icon: const Icon(Icons.rate_review),
                    label: const Text('قيم العقار'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentBlue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'التقييمات:',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<List<Rating>>(
                    future: _ratingsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.primaryBlue,
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'خطأ في جلب التقييمات: ${snapshot.error}',
                          ),
                        );
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Text('لا توجد تقييمات لهذا العقار.'),
                        );
                      } else {
                        return ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: snapshot.data!.length,
                          itemBuilder: (context, index) {
                            final rating = snapshot.data![index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          rating.user.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const Spacer(),
                                        Row(
                                          children: List.generate(5, (
                                            starIndex,
                                          ) {
                                            return Icon(
                                              starIndex < rating.stars
                                                  ? Icons.star
                                                  : Icons.star_border,
                                              color: Colors.amber,
                                              size: 16,
                                            );
                                          }),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    if (rating.comment != null &&
                                        rating.comment!.isNotEmpty)
                                      Text(rating.comment!),
                                    const SizedBox(height: 5),
                                    Text(
                                      rating.createdAt.substring(0, 10),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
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
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: _openWhatsApp,
        child: const Icon(Icons.chat, color: Colors.white, size: 32),
      ),
    );
  }
}
