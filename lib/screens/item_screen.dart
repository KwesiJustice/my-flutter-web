class Item {

  Item({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
  }) {
    if (price < 0) throw ArgumentError('Price cannot be negative');
    if (quantity < 0) throw ArgumentError('Quantity cannot be negative');
  }

  factory Item.fromJson(Map<String, dynamic> json) {
    try {
      int id = 0;
      if (json['id'] is int) {
        id = json['id'];
      } else if (json['id'] is String) {
        id = int.tryParse(json['id']) ?? 0;
      }
      final String name = json['name']?.toString() ?? 'Unnamed';
      double price = 0.0;
      if (json['price'] is num) {
        price = (json['price'] as num).toDouble();
      } else if (json['price'] is String) {
        price = double.tryParse(json['price']) ?? 0.0;
      }
      int quantity = 0;
      if (json['quantity'] is int) {
        quantity = json['quantity'];
      } else if (json['quantity'] is String) {
        quantity = int.tryParse(json['quantity']) ?? 0;
      }
      return Item(
        id: id,
        name: name,
        price: price,
        quantity: quantity,
      );
    } catch (e) {
      throw FormatException('Failed to parse Item: $e');
    }
  }
  final int id;
  final String name;
  final double price;
  final int quantity;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }

  Item copyWith({int? id, String? name, double? price, int? quantity}) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Item &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          price == other.price &&
          quantity == other.quantity;

  @override
  int get hashCode => Object.hash(id, name, price, quantity);

  @override
  String toString() => 'Item(id: $id, name: $name, price: $price, quantity: $quantity)';

  static bool isValidJson(Map<String, dynamic> json) {
    return json.containsKey('id') && json.containsKey('name') && json.containsKey('price') && json.containsKey('quantity');
  }
}