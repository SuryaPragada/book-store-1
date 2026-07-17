import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../services/cart_service.dart';
import '../../../services/wishlist_service.dart';

class CollectionBooksScreen extends StatelessWidget {
  final String collectionId;
  final String collectionName;

  CollectionBooksScreen({
    super.key,
    required this.collectionId,
    required this.collectionName,
  });

  final WishlistService _wishlistService = WishlistService();
  final CartService _cartService = CartService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(collectionName),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _wishlistService.getBooks(collectionId),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final books = snapshot.data?.docs ?? [];

          if (books.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 20),
                  Text(
                    "No books in this collection",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final doc = books[index];
              final data = doc.data();

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 15),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 80,
                        height: 110,
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.shade50,
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: data["imageUrl"] != null &&
                                data["imageUrl"] != ""
                            ? Image.network(
                                data["imageUrl"],
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (_, __, ___) =>
                                        const Icon(
                                  Icons.menu_book,
                                  size: 40,
                                ),
                              )
                            : const Icon(
                                Icons.menu_book,
                                size: 40,
                              ),
                      ),

                      const SizedBox(width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              data["title"],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              data["author"],
                              style: const TextStyle(
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              "₹${data["price"]}",
                              style: const TextStyle(
                                color: Colors.deepPurple,
                                fontWeight:
                                    FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                                                        const SizedBox(height: 15),

                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          Colors.deepPurple,
                                      foregroundColor:
                                          Colors.white,
                                    ),
                                    icon: const Icon(
                                      Icons.shopping_cart,
                                      size: 18,
                                    ),
                                    label: const Text(
                                      "Move to Cart",
                                    ),
                                    onPressed: () async {
                                      await _cartService.addToCart(
                                        bookId: doc.id,
                                        title: data["title"],
                                        price: (data["price"] as num)
                                            .toDouble(),
                                        image: data["imageUrl"] ?? "",
                                      );

                                      await _wishlistService.removeBook(
                                        collectionId: collectionId,
                                        bookId: doc.id,
                                      );

                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Moved to Cart 🛒",
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ),

                                const SizedBox(width: 10),

                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () async {
                                    await _wishlistService.removeBook(
                                      collectionId: collectionId,
                                      bookId: doc.id,
                                    );

                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "Removed from Wishlist ❤️",
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}