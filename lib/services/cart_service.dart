import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _cart {
    final uid = auth.currentUser!.uid;

    return firestore
        .collection("users")
        .doc(uid)
        .collection("cart");
  }

  // =========================
  // Add Book to Cart
  // =========================

  Future<void> addToCart({
    required String bookId,
    required String title,
    required double price,
    required String image,
  }) async {
    try {
      final query = await _cart
          .where("bookId", isEqualTo: bookId)
          .limit(1)
          .get();

      // Book already exists
      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;

        final quantity = doc["quantity"] ?? 1;

        await doc.reference.update({
          "quantity": quantity + 1,
        });

        return;
      }

      // New Book
      await _cart.add({
        "bookId": bookId,
        "title": title,
        "price": price,
        "imageUrl": image,
        "quantity": 1,
        "createdAt": Timestamp.now(),
      });
    } catch (e) {
      print(e);
      rethrow;
    }
  }

  // =========================
  // Cart Stream
  // =========================

  Stream<QuerySnapshot<Map<String, dynamic>>> getCart() {
    return _cart
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  // =========================
  // Increase Quantity
  // =========================

  Future<void> increaseQuantity(String docId) async {
    final doc = await _cart.doc(docId).get();

    if (!doc.exists) return;

    final quantity = doc["quantity"] ?? 1;

    await doc.reference.update({
      "quantity": quantity + 1,
    });
  }

  // =========================
  // Decrease Quantity
  // =========================

  Future<void> decreaseQuantity(String docId) async {
    final doc = await _cart.doc(docId).get();

    if (!doc.exists) return;

    final quantity = doc["quantity"] ?? 1;

    if (quantity <= 1) {
      await removeItem(docId);
      return;
    }

    await doc.reference.update({
      "quantity": quantity - 1,
    });
  }

  // =========================
  // Delete Item
  // =========================

  Future<void> removeItem(String docId) async {
    await _cart.doc(docId).delete();
  }

  // =========================
  // Clear Cart
  // =========================

  Future<void> clearCart() async {
    final snapshot = await _cart.get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}