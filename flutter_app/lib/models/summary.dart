class DailySummary {
  final String id;
  final String date;
  final String totalAmount;
  final String gpayAmount;
  final String cashAmount;
  final int orderCount;
  final DateTime createdAt;

  DailySummary({
    required this.id,
    required this.date,
    required this.totalAmount,
    required this.gpayAmount,
    required this.cashAmount,
    required this.orderCount,
    required this.createdAt,
  });

  factory DailySummary.fromJson(Map<String, dynamic> json) {
    return DailySummary(
      id: json['id'],
      date: json['date'],
      totalAmount: json['total_amount'],
      gpayAmount: json['gpay_amount'],
      cashAmount: json['cash_amount'],
      orderCount: json['order_count'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'total_amount': totalAmount,
      'gpay_amount': gpayAmount,
      'cash_amount': cashAmount,
      'order_count': orderCount,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class WeeklySummary {
  final String id;
  final String weekStart;
  final String weekEnd;
  final String totalAmount;
  final String gpayAmount;
  final String cashAmount;
  final int orderCount;
  final DateTime createdAt;

  WeeklySummary({
    required this.id,
    required this.weekStart,
    required this.weekEnd,
    required this.totalAmount,
    required this.gpayAmount,
    required this.cashAmount,
    required this.orderCount,
    required this.createdAt,
  });

  factory WeeklySummary.fromJson(Map<String, dynamic> json) {
    return WeeklySummary(
      id: json['id'],
      weekStart: json['week_start'],
      weekEnd: json['week_end'],
      totalAmount: json['total_amount'],
      gpayAmount: json['gpay_amount'],
      cashAmount: json['cash_amount'],
      orderCount: json['order_count'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'week_start': weekStart,
      'week_end': weekEnd,
      'total_amount': totalAmount,
      'gpay_amount': gpayAmount,
      'cash_amount': cashAmount,
      'order_count': orderCount,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class MonthlySummary {
  final String id;
  final String month;
  final String totalAmount;
  final String gpayAmount;
  final String cashAmount;
  final int orderCount;
  final DateTime createdAt;

  MonthlySummary({
    required this.id,
    required this.month,
    required this.totalAmount,
    required this.gpayAmount,
    required this.cashAmount,
    required this.orderCount,
    required this.createdAt,
  });

  factory MonthlySummary.fromJson(Map<String, dynamic> json) {
    return MonthlySummary(
      id: json['id'],
      month: json['month'],
      totalAmount: json['total_amount'],
      gpayAmount: json['gpay_amount'],
      cashAmount: json['cash_amount'],
      orderCount: json['order_count'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'month': month,
      'total_amount': totalAmount,
      'gpay_amount': gpayAmount,
      'cash_amount': cashAmount,
      'order_count': orderCount,
      'created_at': createdAt.toIso8601String(),
    };
  }
}