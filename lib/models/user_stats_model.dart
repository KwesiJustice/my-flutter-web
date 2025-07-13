  import 'package:cloud_firestore/cloud_firestore.dart';

/// Returns a UserStats object with default values for a new user.
  UserStats initial() {
    return UserStats(
      registrationDate: DateTime.now(),
      totalPurchases: 0,
      totalAmountSpent: 0.0,
      mostFrequentProducts: [],
      lastPurchaseDate: null,
      averagePurchaseValue: 0.0,
      totalItemsPurchased: 0,
      visitFrequency: '',
      loyaltyPoints: 0,
      favoriteCategories: [],
      favoriteBrands: [],
      cartAbandonmentRate: 0.0,
      averageTimeBetweenPurchasesDays: 0.0,
      preferredPaymentMethod: '',
      recentPurchases: [],
      feedback: [],
    );
  }


class UserStats {

  UserStats({
    required this.registrationDate,
    required this.totalPurchases,
    required this.totalAmountSpent,
    required this.mostFrequentProducts,
    required this.lastPurchaseDate,
    required this.averagePurchaseValue,
    required this.totalItemsPurchased,
    required this.visitFrequency,
    required this.loyaltyPoints,
    required this.favoriteCategories,
    required this.favoriteBrands,
    required this.cartAbandonmentRate,
    required this.averageTimeBetweenPurchasesDays,
    required this.preferredPaymentMethod,
    required this.recentPurchases,
    required this.feedback,
  });

  factory UserStats.fromMap(Map<String, dynamic> map) {
    return UserStats(
      registrationDate: (map['registrationDate'] as Timestamp).toDate(),
      totalPurchases: map['totalPurchases'] ?? 0,
      totalAmountSpent: (map['totalAmountSpent'] as num?)?.toDouble() ?? 0.0,
      mostFrequentProducts: (map['mostFrequentProducts'] as List<dynamic>? ?? [])
          .map((e) => FrequentProduct.fromMap(e)).toList(),
      lastPurchaseDate: map['lastPurchaseDate'] != null ? (map['lastPurchaseDate'] as Timestamp).toDate() : null,
      averagePurchaseValue: (map['averagePurchaseValue'] as num?)?.toDouble() ?? 0.0,
      totalItemsPurchased: map['totalItemsPurchased'] ?? 0,
      visitFrequency: map['visitFrequency'] ?? '',
      loyaltyPoints: map['loyaltyPoints'] ?? 0,
      favoriteCategories: List<String>.from(map['favoriteCategories'] ?? []),
      favoriteBrands: List<String>.from(map['favoriteBrands'] ?? []),
      cartAbandonmentRate: (map['cartAbandonmentRate'] as num?)?.toDouble() ?? 0.0,
      averageTimeBetweenPurchasesDays: (map['averageTimeBetweenPurchasesDays'] as num?)?.toDouble() ?? 0.0,
      preferredPaymentMethod: map['preferredPaymentMethod'] ?? '',
      recentPurchases: (map['recentPurchases'] as List<dynamic>? ?? [])
          .map((e) => RecentPurchase.fromMap(e)).toList(),
      feedback: (map['feedback'] as List<dynamic>? ?? [])
          .map((e) => UserFeedback.fromMap(e)).toList(),
    );
  }
  final DateTime registrationDate;
  final int totalPurchases;
  final double totalAmountSpent;
  final List<FrequentProduct> mostFrequentProducts;
  final DateTime? lastPurchaseDate;
  final double averagePurchaseValue;
  final int totalItemsPurchased;
  final String visitFrequency;
  final int loyaltyPoints;
  final List<String> favoriteCategories;
  final List<String> favoriteBrands;
  final double cartAbandonmentRate;
  final double averageTimeBetweenPurchasesDays;
  final String preferredPaymentMethod;
  final List<RecentPurchase> recentPurchases;
  final List<UserFeedback> feedback;

  Map<String, dynamic> toMap() {
    return {
      'registrationDate': Timestamp.fromDate(registrationDate),
      'totalPurchases': totalPurchases,
      'totalAmountSpent': totalAmountSpent,
      'mostFrequentProducts': mostFrequentProducts.map((e) => e.toMap()).toList(),
      'lastPurchaseDate': lastPurchaseDate != null ? Timestamp.fromDate(lastPurchaseDate!) : null,
      'averagePurchaseValue': averagePurchaseValue,
      'totalItemsPurchased': totalItemsPurchased,
      'visitFrequency': visitFrequency,
      'loyaltyPoints': loyaltyPoints,
      'favoriteCategories': favoriteCategories,
      'favoriteBrands': favoriteBrands,
      'cartAbandonmentRate': cartAbandonmentRate,
      'averageTimeBetweenPurchasesDays': averageTimeBetweenPurchasesDays,
      'preferredPaymentMethod': preferredPaymentMethod,
      'recentPurchases': recentPurchases.map((e) => e.toMap()).toList(),
      'feedback': feedback.map((e) => e.toMap()).toList(),
    };
  }

  UserStats copyWith({
    DateTime? registrationDate,
    int? totalPurchases,
    double? totalAmountSpent,
    List<FrequentProduct>? mostFrequentProducts,
    DateTime? lastPurchaseDate,
    double? averagePurchaseValue,
    int? totalItemsPurchased,
    String? visitFrequency,
    int? loyaltyPoints,
    List<String>? favoriteCategories,
    List<String>? favoriteBrands,
    double? cartAbandonmentRate,
    double? averageTimeBetweenPurchasesDays,
    String? preferredPaymentMethod,
    List<RecentPurchase>? recentPurchases,
    List<UserFeedback>? feedback,
  }) {
    return UserStats(
      registrationDate: registrationDate ?? this.registrationDate,
      totalPurchases: totalPurchases ?? this.totalPurchases,
      totalAmountSpent: totalAmountSpent ?? this.totalAmountSpent,
      mostFrequentProducts: mostFrequentProducts ?? this.mostFrequentProducts,
      lastPurchaseDate: lastPurchaseDate ?? this.lastPurchaseDate,
      averagePurchaseValue: averagePurchaseValue ?? this.averagePurchaseValue,
      totalItemsPurchased: totalItemsPurchased ?? this.totalItemsPurchased,
      visitFrequency: visitFrequency ?? this.visitFrequency,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      favoriteCategories: favoriteCategories ?? this.favoriteCategories,
      favoriteBrands: favoriteBrands ?? this.favoriteBrands,
      cartAbandonmentRate: cartAbandonmentRate ?? this.cartAbandonmentRate,
      averageTimeBetweenPurchasesDays: averageTimeBetweenPurchasesDays ?? this.averageTimeBetweenPurchasesDays,
      preferredPaymentMethod: preferredPaymentMethod ?? this.preferredPaymentMethod,
      recentPurchases: recentPurchases ?? this.recentPurchases,
      feedback: feedback ?? this.feedback,
    );
  }
}

class FrequentProduct {

  FrequentProduct({required this.productId, required this.name, required this.count});

  factory FrequentProduct.fromMap(Map<String, dynamic> map) {
    return FrequentProduct(
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      count: map['count'] ?? 0,
    );
  }
  final String productId;
  final String name;
  final int count;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'count': count,
    };
  }
}

class RecentPurchase {

  RecentPurchase({required this.date, required this.amount, required this.items, required this.products});

  factory RecentPurchase.fromMap(Map<String, dynamic> map) {
    return RecentPurchase(
      date: (map['date'] as Timestamp).toDate(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      items: map['items'] ?? 0,
      products: List<String>.from(map['products'] ?? []),
    );
  }
  final DateTime date;
  final double amount;
  final int items;
  final List<String> products;

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'amount': amount,
      'items': items,
      'products': products,
    };
  }
}

class UserFeedback {

  UserFeedback({required this.date, required this.rating, required this.comment});

  factory UserFeedback.fromMap(Map<String, dynamic> map) {
    return UserFeedback(
      date: (map['date'] as Timestamp).toDate(),
      rating: map['rating'] ?? 0,
      comment: map['comment'] ?? '',
    );
  }
  final DateTime date;
  final int rating;
  final String comment;

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'rating': rating,
      'comment': comment,
    };
  }
}
