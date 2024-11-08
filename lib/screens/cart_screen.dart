import 'package:flutter/material.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:provider/provider.dart';
 

class CartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final cartItems = cartProvider.cartItems;  // Get the list of items from the provider

    return Scaffold(
      appBar: AppBar(title: const Text("Cart")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return ListTile(
                  title: Text(item.name),
                  subtitle: Text("Price: \$${item.price} x ${item.quantity}"),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text("Total: \$${cartProvider.totalPrice}"),
          ),
        ],
      ),
    );
  }
}