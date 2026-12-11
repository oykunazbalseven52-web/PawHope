class CartItem {
  final String productId;
  final int quantity;
  const CartItem({required this.productId, required this.quantity});
  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    productId: json['productId'] as String,
    quantity: (json['quantity'] as num).toInt(),
  );
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'quantity': quantity,
  };
  CartItem copyWith({int? quantity}) =>
      CartItem(productId: productId, quantity: quantity ?? this.quantity);
}
