import 'package:cloud_firestore/cloud_firestore.dart';

class BookModel {
  final String id;
  final String title;
  final String author;
  final String description;
  final double price;
  final double originalPrice;
  final String imageUrl;
  final String category;
  final String type;
  final int stock;
  final double rating;
  final bool isFeatured;
  final DateTime createdAt;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.imageUrl,
    required this.category,
    required this.type,
    required this.stock,
    required this.rating,
    required this.isFeatured,
    required this.createdAt,
  });

  factory BookModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is int) return value.toDouble();
      if (value is double) return value;
      return double.tryParse(value.toString()) ?? 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      return int.tryParse(value.toString()) ?? 0;
    }

    return BookModel(
      id: doc.id,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      description: data['description'] ?? '',
      price: parseDouble(data['price']),
      originalPrice: parseDouble(data['originalPrice']),
      imageUrl: data['imageUrl'] ?? '',
      category: data['category'] ?? '',
      type: data['type'] ?? 'new',
      stock: parseInt(data['stock']),
      rating: parseDouble(data['rating']),
      isFeatured: data['isFeatured'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'description': description,
      'price': price,
      'originalPrice': originalPrice,
      'imageUrl': imageUrl,
      'category': category,
      'type': type,
      'stock': stock,
      'rating': rating,
      'isFeatured': isFeatured,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}