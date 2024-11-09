import 'package:flutter/material.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cart;

  const CartScreen({Key? key, required this.cart}) : super(key: key);

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  double _calculateTotalPrice() {
    return widget.cart.fold(0, (total, product) => total + (product['price'] as double));
  }

  void _checkout() {
    // Implement checkout logic here, such as choosing a payment method
  }

  @override
  Widget build(BuildContext context) {
    double totalPrice = _calculateTotalPrice();

    return Scaffold(
      appBar: AppBar(title: const Text("Cart")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: widget.cart.length,
              itemBuilder: (context, index) {
                final product = widget.cart[index];
                return ListTile(
                  title: Text(product['name']),
                  subtitle: Text('Price: \$${product['price']}'),
                  trailing: Text('Qty: ${product['quantity']}'),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text('Total Price: \$${totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                DropdownButton<String>(
                  hint: const Text("Select Payment Method"),
                  items: [
                    DropdownMenuItem(value: 'credit_card', child: Text("Credit Card")),
                    DropdownMenuItem(value: 'cash', child: Text("Cash")),
                    DropdownMenuItem(value: 'mobile_money', child: Text("Mobile Money")),
                  ],
                  onChanged: (value) {
                    // Handle payment method selection here
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _checkout,
                  child: const Text("Proceed to Checkout"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}