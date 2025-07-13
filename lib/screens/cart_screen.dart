import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pos/models/cart_model.dart';
import 'package:pos/models/user_stats_model.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:pos/services/user_stats_service.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  CartScreenState createState() => CartScreenState();
}

class CartScreenState extends State<CartScreen> {
  // Show a success dialog
  void _showSuccessDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Success'),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Show an error dialog
  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  String? _selectedPaymentMethod;
  double _totalAmount = 0.0;
  double? amountReceived;
  double? balance;
  TextEditingController searchController = TextEditingController();
  List<CartModel> filteredItems = [];
  @override
  void initState() {
    super.initState();
    _calculateTotal();
    _loadLastPaymentMethod();
  }

  Future<void> _loadLastPaymentMethod() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedPaymentMethod = prefs.getString('lastPaymentMethod');
    });
  }

  Future<void> _saveLastPaymentMethod(String? method) async {
    final prefs = await SharedPreferences.getInstance();
    if (method != null) {
      await prefs.setString('lastPaymentMethod', method);
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _updateItemQuantity(CartModel item, int quantityChange) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final int newQty = item.quantity + quantityChange;
    if (newQty > 0) {
      cartProvider.removeProductFromCart(item.id);
      cartProvider.addProductToCart(CartModel(
        id: item.id,
        name: item.name,
        price: item.price,
        quantity: newQty,
      ));
      _calculateTotal();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantity cannot be less than 1')),
      );
    }
  }

  void _removeItemFromCart(CartModel item) {
    Provider.of<CartProvider>(context, listen: false).removeProductFromCart(item.id);
    _calculateTotal();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.name} removed from cart')),
    );
  }

  void _calculateTotal() {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    setState(() {
      _totalAmount = cartProvider.totalPrice;
    });
  }

  void _showLoadingDialog([String? message]) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(message ?? 'Processing...')),
          ],
        ),
      ),
    );
  }

  void _hideLoadingDialog() {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  Future<bool> _handleCashPayment() async {
    final controller = TextEditingController();
    return await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Cash Payment'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total amount to be paid: \$${_totalAmount.toStringAsFixed(2)}'),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Enter amount received',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        if (value.isEmpty || double.tryParse(value) == null) {
                          amountReceived = null;
                          balance = null;
                        } else {
                          amountReceived = double.tryParse(value);
                          balance = (amountReceived ?? 0) - _totalAmount;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  if (balance != null)
                    Text(
                      balance! >= 0
                          ? 'Change to return: \$${balance!.toStringAsFixed(2)}'
                          : 'Insufficient amount received.',
                      style: TextStyle(
                        color: balance! >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (balance != null && balance! >= 0) {
                      Navigator.of(context).pop(true);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Amount received is insufficient')),
                      );
                    }
                  },
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    ) ?? false;
  }

  Future<void> _checkout() async {
    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method')),
      );
      return;
    }
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final cartItems = cartProvider.cartItems;
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cart is empty. Add items before checkout.')),
      );
      return;
    }
    // Check for insufficient stock before proceeding
    bool hasInsufficientStock = false;
    for (var item in cartItems) {
      final productRef = FirebaseFirestore.instance.collection('products').doc(item.id);
      final productSnapshot = await productRef.get();
      if (!productSnapshot.exists || (productSnapshot['quantity'] as int) < item.quantity) {
        hasInsufficientStock = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Insufficient stock for ${item.name}')),
        );
        break;
      }
    }
    if (hasInsufficientStock) return;
    try {
      _showLoadingDialog('Processing payment...');
      if (_selectedPaymentMethod == 'Cash') {
        final bool isConfirmed = await _handleCashPayment();
        if (isConfirmed) {
          await _processPayment('Cash', cartItems);
          await _generateReceipt(cartItems);
          cartProvider.clearCart();
          _calculateTotal();
          _showSuccessDialog('Cash payment completed successfully!');
        }
      } else {
        await _processPayment(_selectedPaymentMethod!, cartItems);
        await _generateReceipt(cartItems);
        cartProvider.clearCart();
        _calculateTotal();
        _showSuccessDialog('${_selectedPaymentMethod!} payment completed successfully!');
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Payment processing failed: $e');
      }
    } finally {
      _hideLoadingDialog();
    }
  }

  Future<void> _processPayment(String paymentMethod, List<CartModel> cartItems) async {
    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final transactionRef = FirebaseFirestore.instance.collection('transactions').doc();
        transaction.set(transactionRef, {
          'paymentMethod': paymentMethod,
          'totalAmount': _totalAmount,
          'amountReceived': amountReceived ?? 0.0,
          'balance': balance ?? 0.0,
          'items': cartItems
              .map((item) => {
                    'name': item.name,
                    'quantity': item.quantity,
                    'price': item.price,
                  })
              .toList(),
          'timestamp': FieldValue.serverTimestamp(),
        });
        for (var item in cartItems) {
          final productRef = FirebaseFirestore.instance.collection('products').doc(item.id);
          final productSnapshot = await transaction.get(productRef);
          if (!productSnapshot.exists) {
            throw Exception('Product not found: ${item.name}');
          }
          final currentQty = productSnapshot['quantity'] as int;
          final newQty = currentQty - item.quantity;
          if (newQty < 0) {
            throw Exception('Insufficient stock for ${item.name}');
          }
          transaction.update(productRef, {'quantity': newQty});
        }
        // --- USER STATS UPDATE ---
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          final userId = user.uid;
          final userStatsService = UserStatsService();
  final userStats = await userStatsService.fetchOrCreateUserStats(userId);
          // Update stats fields
          final now = DateTime.now();
          final newTotalPurchases = userStats.totalPurchases + 1;
          final newTotalAmountSpent = userStats.totalAmountSpent + _totalAmount;
          final newTotalItemsPurchased = userStats.totalItemsPurchased + cartItems.fold(0, (s, item) => s + item.quantity);
          final newRecentPurchases = List<RecentPurchase>.from(userStats.recentPurchases);
          newRecentPurchases.insert(0, RecentPurchase(
            date: now,
            amount: _totalAmount,
            items: cartItems.fold(0, (s, item) => s + item.quantity),
            products: cartItems.map((e) => e.id).toList(),
          ));
          if (newRecentPurchases.length > 5) newRecentPurchases.length = 5;
          // Update most frequent products
          final Map<String, FrequentProduct> freqMap = { for (var p in userStats.mostFrequentProducts) p.productId: p };
          for (var item in cartItems) {
            if (freqMap.containsKey(item.id)) {
              freqMap[item.id] = FrequentProduct(
                productId: item.id,
                name: item.name,
                count: freqMap[item.id]!.count + item.quantity,
              );
            } else {
              freqMap[item.id] = FrequentProduct(
                productId: item.id,
                name: item.name,
                count: item.quantity,
              );
            }
          }
          final newMostFrequentProducts = freqMap.values.toList();
          // Average purchase value
          final newAveragePurchaseValue = newTotalAmountSpent / newTotalPurchases;
          // Average time between purchases
          double newAvgTimeBetweenPurchases = userStats.averageTimeBetweenPurchasesDays;
          if (userStats.lastPurchaseDate != null) {
            final diff = now.difference(userStats.lastPurchaseDate!).inDays;
            newAvgTimeBetweenPurchases =
              ((userStats.averageTimeBetweenPurchasesDays * userStats.totalPurchases) + diff) / newTotalPurchases;
          }
          // Loyalty points (example: 1 point per $10 spent)
          final newLoyaltyPoints = userStats.loyaltyPoints + (_totalAmount ~/ 10);
          // Preferred payment method
          final newPreferredPaymentMethod = paymentMethod;
          // Update user stats
          final updatedStats = userStats.copyWith(
            totalPurchases: newTotalPurchases,
            totalAmountSpent: newTotalAmountSpent,
            mostFrequentProducts: newMostFrequentProducts,
            lastPurchaseDate: now,
            averagePurchaseValue: newAveragePurchaseValue,
            totalItemsPurchased: newTotalItemsPurchased is int ? newTotalItemsPurchased : newTotalItemsPurchased.toInt(),
            averageTimeBetweenPurchasesDays: newAvgTimeBetweenPurchases,
            preferredPaymentMethod: newPreferredPaymentMethod,
            recentPurchases: newRecentPurchases,
            loyaltyPoints: newLoyaltyPoints,
          );
          await userStatsService.updateUserStats(userId, updatedStats);
        }
        // --- END USER STATS UPDATE ---
      });
      if (mounted) {
        await _saveLastPaymentMethod(paymentMethod);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to process payment: $e')),
        );
      }
    }
  }

  Future<void> _saveCartForLater() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Cart for Later'),
        content: const Text('Are you sure you want to save and clear the cart?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      _showLoadingDialog('Saving cart...');
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String cartJson = json.encode(cartProvider.cartItems.map((item) => {
        'id': item.id,
        'name': item.name,
        'price': item.price,
        'quantity': item.quantity,
      }).toList());
      await prefs.setString('savedCart', cartJson);
      cartProvider.clearCart();
      _calculateTotal();
      if (mounted) {
        _showSuccessDialog('Cart saved for later and cleared');
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Failed to save cart: $e');
      }
    } finally {
      _hideLoadingDialog();
    }
  }

  Future<void> _loadSavedCart() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    // Move dialog helpers above this method to avoid reference before declaration error
    try {
      _showLoadingDialog('Loading saved cart...');
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? savedCart = prefs.getString('savedCart');
      if (savedCart != null) {
        final List<dynamic> cart = json.decode(savedCart);
        cartProvider.clearCart();
        for (var item in cart) {
          cartProvider.addProductToCart(CartModel(
            id: item['id'],
            name: item['name'],
            price: (item['price'] as num).toDouble(),
            quantity: item['quantity'],
          ));
        }
        _calculateTotal();
        if (mounted) {
          _showSuccessDialog('Saved cart loaded');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Failed to load saved cart: $e');
      }
    } finally {
      _hideLoadingDialog();
    }
  // (Removed duplicate dialog helpers at the bottom of the class)
  }

  Future<void> _generateReceipt(List<CartModel> cartItems) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Receipt',
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 16),
              pw.Text('Date: ${DateTime.now()}'),
              pw.Text('Payment Method: $_selectedPaymentMethod'),
              pw.Divider(),
              pw.Text('Items:',
                  style: pw.TextStyle(
                      fontSize: 18, fontWeight: pw.FontWeight.bold)),
              ...cartItems.map((item) {
                return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(item.name),
                    pw.Text('x${item.quantity}'),
                    pw.Text('\$${(item.price * item.quantity).toStringAsFixed(2)}'),
                  ],
                );
              }),
              pw.Divider(),
              pw.Text('Total: \$${_totalAmount.toStringAsFixed(2)}',
                  style: pw.TextStyle(
                      fontSize: 18, fontWeight: pw.FontWeight.bold)),
              if (_selectedPaymentMethod == 'Cash') ...[
                pw.SizedBox(height: 8),
                pw.Text(
                    "Amount Received: \$${amountReceived?.toStringAsFixed(2) ?? '0.00'}"),
                pw.Text("Change: \$${balance?.toStringAsFixed(2) ?? '0.00'}"),
              ],
            ],
          );
        },
      ),
    );
    await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save());
  }

  void searchItems() {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    setState(() {
      filteredItems = cartProvider.cartItems
          .where((item) => item.name
              .toLowerCase()
              .contains(searchController.text.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final isAdmin = userProvider.isAdmin;
    final isCashier = userProvider.isCashier;
    final isCustomer = userProvider.isCustomer;
    if (!isAdmin && !isCashier && !isCustomer) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: const Center(child: Text('You do not have permission to access this page.')),
      );
    }
    final cartProvider = Provider.of<CartProvider>(context);
    final cartItems = cartProvider.cartItems;
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cart summary at the top
            Card(
              color: Colors.blue.shade50,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Items: ${cartItems.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('Total: \$${_totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const Text('Items in Cart:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  return ListTile(
                    title: Text(item.name),
                    subtitle: Text(
                      'Price: \$${item.price}  |  Qty: ${item.quantity}',
                      style: const TextStyle(height: 1.4),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Decrease Quantity',
                          icon: const Icon(Icons.remove, color: Colors.red),
                          onPressed: () => _updateItemQuantity(item, -1),
                        ),
                        SizedBox(
                          width: 40,
                          child: TextFormField(
                            initialValue: item.quantity.toString(),
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onFieldSubmitted: (val) {
                              final qty = int.tryParse(val);
                              if (qty != null && qty > 0) {
                                final diff = qty - item.quantity;
                                if (diff != 0) _updateItemQuantity(item, diff);
                              }
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: 'Increase Quantity',
                          icon: const Icon(Icons.add, color: Colors.green),
                          onPressed: () => _updateItemQuantity(item, 1),
                        ),
                        IconButton(
                          tooltip: 'Remove Item',
                          icon: const Icon(Icons.delete, color: Colors.black),
                          onPressed: () => _removeItemFromCart(item),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            const Text('Select Payment Method:'),
            RadioListTile<String>(
              title: const Text('Cash'),
              value: 'Cash',
              groupValue: _selectedPaymentMethod,
              onChanged: (value) {
                setState(() => _selectedPaymentMethod = value);
                _saveLastPaymentMethod(value);
              },
            ),
            RadioListTile<String>(
              title: const Text('Other'),
              value: 'Other',
              groupValue: _selectedPaymentMethod,
              onChanged: (value) {
                setState(() => _selectedPaymentMethod = value);
                _saveLastPaymentMethod(value);
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: (isAdmin || isCashier) && cartItems.isNotEmpty && _selectedPaymentMethod != null ? _checkout : null,
                    child: const Text('Proceed to Payment'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: cartItems.isNotEmpty ? _saveCartForLater : null,
                    child: const Text('Save Cart for Later'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loadSavedCart,
                    child: const Text('Load Saved Cart'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
