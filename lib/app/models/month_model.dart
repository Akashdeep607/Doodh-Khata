import 'package:cloud_firestore/cloud_firestore.dart';

class MonthModel {
  final String id;
  final String userId;
  final int year;
  final int month;
  final double totalLiters;
  final double totalAmount;

  MonthModel({
    required this.id,
    required this.userId,
    required this.year,
    required this.month,
    required this.totalLiters,
    required this.totalAmount,
  });

  factory MonthModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MonthModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      year: (data['year'] as num).toInt(),
      month: (data['month'] as num).toInt(),
      totalLiters: (data['totalLiters'] as num).toDouble(),
      totalAmount: (data['totalAmount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'year': year,
      'month': month,
      'totalLiters': totalLiters,
      'totalAmount': totalAmount,
    };
  }

  MonthModel copyWith({
    double? totalLiters,
    double? totalAmount,
  }) {
    return MonthModel(
      id: id,
      userId: userId,
      year: year,
      month: month,
      totalLiters: totalLiters ?? this.totalLiters,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  static String buildId(int year, int month) {
    return '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
  }
}
