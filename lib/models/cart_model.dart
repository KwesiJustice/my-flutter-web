//

class CartModel {

  CartModel(
      {required this.id,
      required this.name,
      required this.price,
      required this.quantity});
  final String id;
  final String name;
  final double price;
  final int quantity;
}
