import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../services/wishlist_service.dart';
import 'collection_books_screen.dart';

class WishlistScreen extends StatelessWidget {
  WishlistScreen({super.key});

  final WishlistService service = WishlistService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f6f6),

      appBar: AppBar(
        title: const Text(
          "Wishlist Collections",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("New Collection"),
        onPressed: () {
          _showCreateDialog(context);
        },
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: service.getCollections(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          final collections = snapshot.data?.docs ?? [];

          if (collections.isEmpty) {
            return const Center(
              child: Text(
                "No Wishlist Collections",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: collections.length,
            itemBuilder: (context, index) {
              final collection = collections[index];

              return _collectionCard(
                context,
                collection,
              );
            },
          );
        },
      ),
    );
  }
    Widget _collectionCard(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> collection,
  ) {
    final data = collection.data();

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CollectionBooksScreen(
                collectionId: collection.id,
                collectionName: data["name"],
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              SizedBox(
                height: 95,
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: service.getBooks(collection.id),
                  builder: (context, snapshot) {
                    final books = snapshot.data?.docs ?? [];

                    return Row(
                      children: List.generate(4, (index) {
                        if (index >= books.length) {
                          return Expanded(
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.menu_book,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        }

                        final image =
                            books[index]["imageUrl"] ?? "";

                        return Expanded(
                          child: Container(
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(10),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: image.isNotEmpty
                                ? Image.network(
                                    image,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (_, __, ___) =>
                                            const Icon(
                                      Icons.menu_book,
                                    ),
                                  )
                                : const Icon(
                                    Icons.menu_book,
                                  ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),

              const SizedBox(height: 15),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  data["name"],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(
                    data["isPrivate"]
                        ? Icons.lock
                        : Icons.public,
                    size: 18,
                    color: Colors.grey,
                  ),

                  const SizedBox(width: 6),

                  Text(
                    data["isPrivate"]
                        ? "Private"
                        : "Public",
                  ),

                  const Text(" • "),

                  Text(
                    "${data["bookCount"]} Books",
                  ),

                  const Spacer(),

                  PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == "delete") {
                        await service.deleteCollection(
                          collection.id,
                        );
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: "delete",
                        child: Text("Delete"),
                      ),
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Create Collection"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: "Collection Name",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isEmpty) return;

                await service.createCollection(
                  name: controller.text.trim(),
                );

                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text("Create"),
            ),
          ],
        );
      },
    );
  }
}