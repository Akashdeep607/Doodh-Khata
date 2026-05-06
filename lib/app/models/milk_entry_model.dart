import 'package:cloud_firestore/cloud_firestore.dart';

class MilkEntry {
  final String id;
  final String userId;
  final DateTime date;
  final double liters;
  final double pricePerLiter;
  final double total;
  final String monthId;

  MilkEntry({
    required this.id,
    required this.userId,
    required this.date,
    required this.liters,
    required this.pricePerLiter,
    required this.monthId,
  }) : total = liters * pricePerLiter;

  MilkEntry.withTotal({
    required this.id,
    required this.userId,
    required this.date,
    required this.liters,
    required this.pricePerLiter,
    required this.total,
    required this.monthId,
  });

  factory MilkEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MilkEntry.withTotal(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      date: (data['date'] as Timestamp).toDate(),
      liters: (data['liters'] as num).toDouble(),
      pricePerLiter: (data['pricePerLiter'] as num).toDouble(),
      total: (data['total'] as num).toDouble(),
      monthId: data['monthId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'liters': liters,
      'pricePerLiter': pricePerLiter,
      'total': total,
      'monthId': monthId,
    };
  }

  MilkEntry copyWith({
    String? id,
    String? userId,
    DateTime? date,
    double? liters,
    double? pricePerLiter,
    String? monthId,
  }) {
    final newLiters = liters ?? this.liters;
    final newPrice = pricePerLiter ?? this.pricePerLiter;
    return MilkEntry.withTotal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      liters: newLiters,
      pricePerLiter: newPrice,
      total: newLiters * newPrice,
      monthId: monthId ?? this.monthId,
    );
  }
}
