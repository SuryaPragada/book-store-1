import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/book_model.dart';

class BookService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<BookModel>> getBooks() {
    return _firestore
        .collection('books')
        .snapshots()
        .map((snapshot) {
      debugPrint('BOOKS FOUND: ${snapshot.docs.length}');

      return snapshot.docs
          .map((doc) => BookModel.fromFirestore(doc))
          .toList();
    });
  }

  Stream<List<BookModel>> getFeaturedBooks() {
    return _firestore
        .collection('books')
        .where('isFeatured', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BookModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<BookModel?> getBookById(String id) async {
    final document =
        await _firestore.collection('books').doc(id).get();

    if (!document.exists) {
      return null;
    }

    return BookModel.fromFirestore(document);
  }
}