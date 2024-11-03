// 
import 'package:flutter/material.dart';
import 'package:pos/models/cart_model.dart';
import 'package:provider/provider.dart';
 

class CartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
      ),
      body: Consumer<CartModel>(
        builder: (context, cart, child) {
          return ListView.builder(
            itemCount: cart.items.length,
            itemBuilder: (context, index) {
              final cartItem = cart.items[index];
              return ListTile(
                title: Text(cartItem.item.name), // Access name through item
                subtitle: Text('Quantity: ${cartItem.quantity}'),
                trailing: Text('\$${cartItem.item.price}'), // Access price through item
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Provider.of<CartModel>(context, listen: false).clearCart();
        },
        child: const Icon(Icons.clear),
      ),
    );
  }
}