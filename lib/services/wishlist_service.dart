import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WishlistService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _collections =>
      _firestore
          .collection("users")
          .doc(_uid)
          .collection("wishlistCollections");

  // =========================================================
  // CREATE COLLECTION
  // =========================================================

  Future<void> createCollection({
    required String name,
    bool isPrivate = true,
  }) async {
    await _collections.add({
      "name": name,
      "isPrivate": isPrivate,
      "bookCount": 0,
      "createdAt": Timestamp.now(),
    });
  }

  // =========================================================
  // GET COLLECTIONS
  // =========================================================

  Stream<QuerySnapshot<Map<String, dynamic>>> getCollections() {
    return _collections
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  // =========================================================
  // DELETE COLLECTION
  // =========================================================

  Future<void> deleteCollection(String collectionId) async {
    await _collections.doc(collectionId).delete();
  }

  // =========================================================
  // RENAME COLLECTION
  // =========================================================

  Future<void> renameCollection({
    required String collectionId,
    required String newName,
  }) async {
    await _collections.doc(collectionId).update({
      "name": newName,
    });
  }

  // =========================================================
  // ADD BOOK TO COLLECTION
  // =========================================================

  Future<void> addBook({
    required String collectionId,
    required String bookId,
    required String title,
    required String imageUrl,
    required double price,
    required String author,
  }) async {
    final bookRef = _collections
        .doc(collectionId)
        .collection("books")
        .doc(bookId);

    await bookRef.set({
      "title": title,
      "imageUrl": imageUrl,
      "price": price,
      "author": author,
      "addedAt": Timestamp.now(),
    });

    await _updateBookCount(collectionId);
  }

  // =========================================================
  // REMOVE BOOK
  // =========================================================

  Future<void> removeBook({
    required String collectionId,
    required String bookId,
  }) async {
    await _collections
        .doc(collectionId)
        .collection("books")
        .doc(bookId)
        .delete();

    await _updateBookCount(collectionId);
  }

  // =========================================================
  // GET BOOKS
  // =========================================================

  Stream<QuerySnapshot<Map<String, dynamic>>> getBooks(
      String collectionId) {
    return _collections
        .doc(collectionId)
        .collection("books")
        .orderBy("addedAt", descending: true)
        .snapshots();
  }

  // =========================================================
  // UPDATE BOOK COUNT
  // =========================================================

  Future<void> _updateBookCount(String collectionId) async {
    final books = await _collections
        .doc(collectionId)
        .collection("books")
        .get();

    await _collections.doc(collectionId).update({
      "bookCount": books.docs.length,
    });
  }
}