class CartItemModel {
  final String id;
  final String bookId;
  final String title;
  final String imageUrl;
  final double price;
  int quantity;

  CartItemModel({
    required this.id,
    required this.bookId,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });

  Map<String, dynamic> toMap() {
    return {
      "bookId": bookId,
      "title": title,
      "imageUrl": imageUrl,
      "price": price,
      "quantity": quantity,
    };
  }

  factory CartItemModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return CartItemModel(
      id: id,
      bookId: map["bookId"],
      title: map["title"],
      imageUrl: map["imageUrl"],
      price: double.parse(map["price"].toString()),
      quantity: int.parse(map["quantity"].toString()),
    );
  }
}