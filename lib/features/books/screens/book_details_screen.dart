import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../models/book_model.dart';
import '../../../services/cart_service.dart';
import '../../../services/wishlist_service.dart';

class BookDetailsScreen extends StatefulWidget {
  final BookModel book;

  const BookDetailsScreen({
    super.key,
    required this.book,
  });

  @override
  State<BookDetailsScreen> createState() =>
      _BookDetailsScreenState();
}

class _BookDetailsScreenState
    extends State<BookDetailsScreen> {

  final CartService _cartService = CartService();
  final WishlistService _wishlistService =
      WishlistService();

  bool _addingToCart = false;

  //======================================================
  // ADD TO CART
  //======================================================

  Future<void> _addToCart() async {

    if (_addingToCart) return;

    setState(() {
      _addingToCart = true;
    });

    try {

      await _cartService.addToCart(
        bookId: widget.book.id,
        title: widget.book.title,
        price: widget.book.price,
        image: widget.book.imageUrl,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Book added to cart 🛒",
          ),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          _addingToCart = false;
        });
      }

    }
  }

  //======================================================
  // SHOW COLLECTIONS
  //======================================================

  Future<void> _showWishlistCollections() async {

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {

        return SafeArea(

          child: StreamBuilder<
              QuerySnapshot<Map<String, dynamic>>>(
            stream: _wishlistService.getCollections(),

            builder: (context, snapshot) {

              if (snapshot.connectionState ==
                  ConnectionState.waiting) {

                return const SizedBox(
                  height: 250,
                  child: Center(
                    child:
                        CircularProgressIndicator(),
                  ),
                );
              }

              final collections =
                  snapshot.data?.docs ?? [];

              return SizedBox(
                height: 450,

                child: Column(

                  children: [

                    const SizedBox(height: 20),

                    const Text(
                      "Save to Wishlist",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const Divider(),

                    Expanded(

                      child: collections.isEmpty

                          ? const Center(
                              child: Text(
                                "No collections found",
                              ),
                            )

                          : ListView.builder(

                              itemCount:
                                  collections.length,

                              itemBuilder:
                                  (context, index) {

                                final collection =
                                    collections[index];

                                final data =
                                    collection.data();

                                return ListTile(

                                  leading: const Icon(
                                    Icons.folder,
                                    color:
                                        Colors.deepPurple,
                                  ),

                                  title: Text(
                                    data["name"],
                                  ),

                                  subtitle: Text(
                                    "${data["bookCount"]} books",
                                  ),

                                  trailing: const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 18,
                                  ),

                                  onTap: () async {

                                    await _wishlistService
                                        .addBook(
                                      collectionId:
                                          collection.id,
                                      bookId:
                                          widget.book.id,
                                      title:
                                          widget.book.title,
                                      author:
                                          widget.book.author,
                                      imageUrl: widget
                                          .book.imageUrl,
                                      price:
                                          widget.book.price,
                                    );

                                    if (!mounted) return;

                                    Navigator.pop(
                                      context,
                                    );

                                    ScaffoldMessenger.of(
                                            context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "Added to Wishlist ❤️",
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                                        const Divider(),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text("Create New Collection"),
                          onPressed: () {
                            Navigator.pop(context);
                            _showCreateCollectionDialog();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  //======================================================
  // CREATE COLLECTION
  //======================================================

  Future<void> _showCreateCollectionDialog() async {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("New Wishlist Collection"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: "Collection name",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            FilledButton(
              onPressed: () async {
                final name = controller.text.trim();

                if (name.isEmpty) return;

                await _wishlistService.createCollection(
                  name: name,
                );

                if (!mounted) return;

                Navigator.pop(context);

                _showWishlistCollections();
              },
              child: const Text("Create"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    final book = widget.book;

    final discount =
        book.originalPrice > book.price &&
                book.originalPrice > 0
            ? (((book.originalPrice - book.price) /
                        book.originalPrice) *
                    100)
                .round()
            : 0;

    return Scaffold(
      backgroundColor: const Color(0xfff7f6fa),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,

        title: const Text(
          "Book Details",
        ),

        actions: [

          IconButton(
            onPressed: _showWishlistCollections,

            icon: const Icon(
              Icons.favorite_border,
              color: Colors.red,
            ),
          ),

        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          20,
          10,
          20,
          120,
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            Center(
              child: Hero(
                tag: "book-${book.id}",

                child: Container(
                  width: 220,
                  height: 300,

                  decoration: BoxDecoration(
                    color:
                        const Color(0xffede7f6),

                    borderRadius:
                        BorderRadius.circular(24),
                  ),

                  clipBehavior:
                      Clip.antiAlias,

                  child: book.imageUrl.isNotEmpty
                      ? Image.network(
                          book.imageUrl,
                          fit: BoxFit.cover,
                        )
                      : const Icon(
                          Icons.menu_book,
                          size: 100,
                        ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            Text(
              book.title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "by ${book.author}",
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 17,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [

                const Icon(
                  Icons.star,
                  color: Colors.amber,
                ),

                const SizedBox(width: 5),

                Text(
                  book.rating.toStringAsFixed(1),
                ),

                const SizedBox(width: 20),

                Chip(
                  label: Text(book.category),
                ),

                const Spacer(),

                Text(
                  "${book.stock} in stock",
                  style: TextStyle(
                    color: book.stock > 0
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
              ],
            ),
                        const SizedBox(height: 30),

            const Text(
              "About this Book",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              book.description.isEmpty
                  ? "No description available."
                  : book.description,
              style: const TextStyle(
                fontSize: 16,
                height: 1.7,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                blurRadius: 12,
                color: Colors.black12,
              ),
            ],
          ),
          child: Row(
            children: [

              /// ADD TO CART
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: const Text("Add to Cart"),
                  onPressed: book.stock == 0
                      ? null
                      : () async {
                          try {
                            await _cartService.addToCart(
                              bookId: book.id,
                              title: book.title,
                              price: book.price,
                              image: book.imageUrl,
                            );

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Book added to Cart 🛒",
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                              ),
                            );
                          }
                        },
                ),
              ),

              const SizedBox(width: 12),

              /// BUY NOW
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff512DA8),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 52),
                  ),
                  onPressed: book.stock == 0
                      ? null
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Buy Now feature coming soon 🚀",
                              ),
                            ),
                          );
                        },
                  child: const Text(
                    "Buy Now",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}