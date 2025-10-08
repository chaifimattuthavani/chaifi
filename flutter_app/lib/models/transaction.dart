import 'menu_item.dart';

class Transaction {
  final String id;
  final List<CartItem> items;
  final String totalAmount;
  final String paymentMethod;
  final String billerName;
  final Map<String, dynamic>? splitPayment;
  final List<Map<String, dynamic>>? extras;
  final Map<String, dynamic>? creditor;
  final DateTime createdAt;
  final String date;
  final String dayName;
  final String time;

  Transaction({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.billerName,
    this.splitPayment,
    this.extras,
    this.creditor,
    required this.createdAt,
    required this.date,
    required this.dayName,
    required this.time,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => CartItem.fromJson(item))
          .toList() ?? [],
      totalAmount: json['total_amount'],
      paymentMethod: json['payment_method'],
      billerName: json['biller_name'] ?? 'Sriram',
      splitPayment: json['split_payment'],
      extras: json['extras'] != null ? List<Map<String, dynamic>>.from(json['extras']) : null,
      creditor: json['creditor'],
      createdAt: DateTime.parse(json['created_at']),
      date: json['date'],
      dayName: json['day_name'],
      time: json['time'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'total_amount': totalAmount,
      'payment_method': paymentMethod,
      'biller_name': billerName,
      'split_payment': splitPayment,
      'extras': extras,
      'creditor': creditor,
      'created_at': createdAt.toIso8601String(),
      'date': date,
      'day_name': dayName,
      'time': time,
    };
  }
}