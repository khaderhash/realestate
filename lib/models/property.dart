import 'package:realestate/models/category.dart'; // استيراد نموذج الفئة
import 'package:realestate/models/image.dart'; // استيراد نموذج الصورة
import 'package:realestate/models/rating.dart'; // استيراد نموذج التقييم

class Property {
  final int id;
  final Category category; // الفئة التابعة لها العقار
  final String title;
  final String description;
  final String price;
  final String currency;
  final String location;
  final String type; // for_sale or for_rent
  final String status; // pending, approved, rejected
  final String? latitude; // ممكن يكون Null
  final String? longitude; // ممكن يكون Null
  final List<PropertyImage> images; // قائمة بالصور
  final double averageRating;
  final int? ratingsCount; // ممكن يكون Null
  final String createdAt;
  // يمكنك إضافة قائمة بالتقييمات إذا كانت ترجع مع تفاصيل العقار
  // final List<Rating>? ratings; // تعليق: أضف هذا إذا كنت تحتاج التقييمات مباشرة مع العقار

  Property({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.price,
    required this.currency,
    required this.location,
    required this.type,
    required this.status,
    this.latitude,
    this.longitude,
    required this.images,
    required this.averageRating,
    this.ratingsCount,
    required this.createdAt,
    // this.ratings, // تعليق: أضف هذا إذا كنت تحتاج التقييمات مباشرة مع العقار
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    var imagesList = json['images'] as List;
    List<PropertyImage> parsedImages = imagesList
        .map((i) => PropertyImage.fromJson(i))
        .toList();

    // يمكنك إضافة تحليل التقييمات هنا إذا كانت ترجع مع العقار
    // List<Rating>? parsedRatings;
    // if (json['ratings'] != null) {
    //   var ratingsList = json['ratings'] as List;
    //   parsedRatings = ratingsList.map((r) => Rating.fromJson(r)).toList();
    // }

    return Property(
      id: json['id'],
      category: Category.fromJson(json['category']),
      title: json['title'],
      description: json['description'],
      price: json['price'],
      currency: json['currency'],
      location: json['location'],
      type: json['type'],
      status: json['status'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      images: parsedImages,
      averageRating: json['average_rating']?.toDouble() ?? 0.0,
      ratingsCount: json['ratings_count'],
      createdAt: json['created_at'],
      // ratings: parsedRatings, // تعليق: أضف هذا إذا كنت تحتاج التقييمات مباشرة مع العقار
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.toJson(),
      'title': title,
      'description': description,
      'price': price,
      'currency': currency,
      'location': location,
      'type': type,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'images': images.map((i) => i.toJson()).toList(),
      'average_rating': averageRating,
      'ratings_count': ratingsCount,
      'created_at': createdAt,
      // 'ratings': ratings?.map((r) => r.toJson()).toList(), // تعليق: أضف هذا إذا كنت تحتاج التقييمات مباشرة مع العقار
    };
  }
}
