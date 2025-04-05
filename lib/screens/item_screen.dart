class Item {
  final int id;
  final String name;
  final double price;
  final int quantity;

  Item({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    try {
      return Item(
        id: json['id'] ?? 0, // Default to 0 if 'id' is missing
        name: json['name'] ?? 'Unnamed', // Default to 'Unnamed' if 'name' is missing
        price: (json['price'] as num?)?.toDouble() ?? 0.0, // Default to 0.0 if 'price' is missing
        quantity: json['quantity'] is int ? json['quantity'] : 0, // Default to 0 if 'quantity' is not an int
      );
    } catch (e) {
      throw FormatException('Failed to parse Item: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }
}