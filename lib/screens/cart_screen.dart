import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos/controllers/cart_controller.dart';
import 'package:pos/screens/payment_screen.dart';
 

class CartScreen extends StatelessWidget {
  final CartController _controller = Get.put(CartController());

    CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
      ),
      body: Obx(() {
        return ListView.builder(
          itemCount: _controller.items.length,
          itemBuilder: (context, index) {
            final item = _controller.items[index];
            return ListTile(
              title: Text(item['name']),
              subtitle: Text('Price: \$${item['price']}'),
              trailing: Text('Qty: ${item['quantity']}'),
              onTap: () {
                // Handle item tap
              },
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => const PaymentScreen());
        },
        child: const Icon(Icons.payment),
      ),
    );
  }
}
