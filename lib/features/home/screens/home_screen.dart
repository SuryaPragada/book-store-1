import 'package:flutter/material.dart';

import '../../../models/book_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/book_service.dart';

import '../../auth/screens/login_screen.dart';
import '../../books/screens/book_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BookService _bookService = BookService();

  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'New Books',
      'icon': Icons.auto_stories_rounded,
    },
    {
      'name': 'Used Books',
      'icon': Icons.recycling_rounded,
    },
    {
      'name': 'E-Books',
      'icon': Icons.tablet_android_rounded,
    },
    {
      'name': 'Academic',
      'icon': Icons.school_rounded,
    },
  ];

  Future<void> _logout() async {
    await AuthService().logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FA),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(),
            ),

            SliverToBoxAdapter(
              child: _buildSearchBar(),
            ),

            SliverToBoxAdapter(
              child: _buildBanner(),
            ),

            SliverToBoxAdapter(
              child: _buildCategories(),
            ),

            SliverToBoxAdapter(
              child: _buildSectionHeader(),
            ),

            SliverToBoxAdapter(
              child: _buildBooksSection(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    final user = AuthService().currentUser;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        18,
        20,
        12,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFF512DA8),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  "Welcome Back 👋",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),

                Text(
                  user?.displayName ?? "Reader",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == "logout") {
                _logout();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: "logout",
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 10),
                    Text("Logout"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SEARCH BAR
  // =========================================================

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 8,
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: "Search Books...",
          prefixIcon: const Icon(
            Icons.search,
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // BANNER
  // =========================================================

  Widget _buildBanner() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      height: 170,
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF512DA8),
            Color(0xFF7E57C2),
          ],
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                Text(
                  "Discover Your\nNext Great Read",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  "Up to 40% Off Selected Books",
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.auto_stories,
            size: 80,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
    // =========================================================
  // CATEGORIES
  // =========================================================

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "Categories",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 14),

        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _categories.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final category = _categories[index];

              return SizedBox(
                width: 82,
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE7F6),
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: Icon(
                        category["icon"],
                        color: const Color(0xFF512DA8),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      category["name"],
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // =========================================================
  // SECTION HEADER
  // =========================================================

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        20,
        20,
        14,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              "Popular Books",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          TextButton(
            onPressed: () {},
            child: const Text("See All"),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // FIRESTORE BOOKS
  // =========================================================

  Widget _buildBooksSection() {
    return StreamBuilder<List<BookModel>>(
      stream: _bookService.getBooks(),
      builder: (context, snapshot) {

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(30),
            child: Center(
              child: Text(
                snapshot.error.toString(),
              ),
            ),
          );
        }

        final books = snapshot.data ?? [];

        if (books.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: Text(
                "No books available.",
              ),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(
            20,
            0,
            20,
            100,
          ),
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(),
          itemCount: books.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, index) {
            return _buildBookCard(
              books[index],
            );
          },
        );
      },
    );
  }
    // =========================================================
  // BOOK CARD
  // =========================================================

  Widget _buildBookCard(BookModel book) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookDetailsScreen(
                book: book,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                blurRadius: 10,
                offset: Offset(0, 4),
                color: Colors.black12,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Hero(
                  tag: "book-${book.id}",
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE7F6),
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: book.imageUrl.isNotEmpty
                        ? Image.network(
                            book.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) =>
                                    const Icon(
                              Icons.menu_book,
                              size: 60,
                              color:
                                  Color(0xFF512DA8),
                            ),
                          )
                        : const Icon(
                            Icons.menu_book,
                            size: 60,
                            color:
                                Color(0xFF512DA8),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                book.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Text(
                    "₹${book.price.toStringAsFixed(0)}",
                    style: const TextStyle(
                      color: Color(0xFF512DA8),
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Spacer(),

                  const Icon(
                    Icons.star,
                    size: 18,
                    color: Colors.amber,
                  ),

                  const SizedBox(width: 2),

                  Text(
                    book.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}