import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/milk_entry_model.dart';
import '../models/month_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference _monthsRef(String userId) =>
      _db.collection('users').doc(userId).collection('months');

  CollectionReference _entriesRef(String userId, String monthId) =>
      _monthsRef(userId).doc(monthId).collection('entries');

  DocumentReference _settingsRef(String userId) =>
      _db.collection('users').doc(userId).collection('settings').doc('prefs');

  Stream<List<MonthModel>> watchMonths(String userId) {
    return _monthsRef(userId)
        .orderBy('year', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(MonthModel.fromFirestore).toList()
          ..sort((a, b) {
            final yearCmp = b.year.compareTo(a.year);
            if (yearCmp != 0) return yearCmp;
            return b.month.compareTo(a.month);
          }));
  }

  Stream<List<MilkEntry>> watchEntries(String userId, String monthId) {
    return _entriesRef(userId, monthId)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(MilkEntry.fromFirestore).toList());
  }

  Future<void> addEntry(String userId, MilkEntry entry) async {
    final monthId = entry.monthId;
    final monthRef = _monthsRef(userId).doc(monthId);
    final entryRef = _entriesRef(userId, monthId).doc();

    await _db.runTransaction((txn) async {
      final monthSnap = await txn.get(monthRef);

      final entryData = entry.toFirestore();

      if (!monthSnap.exists) {
        final parts = monthId.split('-');
        final year = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        txn.set(monthRef, {
          'userId': userId,
          'year': year,
          'month': month,
          'totalLiters': entry.liters,
          'totalAmount': entry.total,
        });
      } else {
        final data = monthSnap.data() as Map<String, dynamic>;
        final prevLiters = (data['totalLiters'] as num).toDouble();
        final prevAmount = (data['totalAmount'] as num).toDouble();
        txn.update(monthRef, {
          'totalLiters': prevLiters + entry.liters,
          'totalAmount': prevAmount + entry.total,
        });
      }

      txn.set(entryRef, entryData);
    });
  }

  Future<void> updateEntry(
      String userId, MilkEntry oldEntry, MilkEntry newEntry) async {
    final monthId = newEntry.monthId;
    final monthRef = _monthsRef(userId).doc(monthId);
    final entryRef = _entriesRef(userId, monthId).doc(newEntry.id);

    await _db.runTransaction((txn) async {
      final monthSnap = await txn.get(monthRef);
      if (!monthSnap.exists) return;

      final data = monthSnap.data() as Map<String, dynamic>;
      final prevLiters = (data['totalLiters'] as num).toDouble();
      final prevAmount = (data['totalAmount'] as num).toDouble();

      final diffLiters = newEntry.liters - oldEntry.liters;
      final diffAmount = newEntry.total - oldEntry.total;

      txn.update(monthRef, {
        'totalLiters': prevLiters + diffLiters,
        'totalAmount': prevAmount + diffAmount,
      });

      txn.set(entryRef, newEntry.toFirestore());
    });
  }

  Future<void> deleteEntry(String userId, MilkEntry entry) async {
    final monthId = entry.monthId;
    final monthRef = _monthsRef(userId).doc(monthId);
    final entryRef = _entriesRef(userId, monthId).doc(entry.id);

    await _db.runTransaction((txn) async {
      final monthSnap = await txn.get(monthRef);
      if (!monthSnap.exists) return;

      final data = monthSnap.data() as Map<String, dynamic>;
      final prevLiters = (data['totalLiters'] as num).toDouble();
      final prevAmount = (data['totalAmount'] as num).toDouble();

      final newLiters = (prevLiters - entry.liters).clamp(0.0, double.infinity);
      final newAmount = (prevAmount - entry.total).clamp(0.0, double.infinity);

      txn.update(monthRef, {
        'totalLiters': newLiters,
        'totalAmount': newAmount,
      });

      txn.delete(entryRef);
    });
  }

  Future<double> getDefaultPrice(String userId) async {
    final snap = await _settingsRef(userId).get();
    if (!snap.exists) return 60.0;
    final data = snap.data() as Map<String, dynamic>;
    return (data['defaultPrice'] as num?)?.toDouble() ?? 60.0;
  }

  Future<void> saveDefaultPrice(String userId, double price) async {
    await _settingsRef(userId).set({'defaultPrice': price}, SetOptions(merge: true));
  }

  Future<List<DateTime>> getEntryDatesForMonth(
      String userId, String monthId) async {
    final snap = await _entriesRef(userId, monthId).get();
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return (data['date'] as Timestamp).toDate();
    }).toList();
  }

  Future<MonthModel?> getMonth(String userId, String monthId) async {
    final snap = await _monthsRef(userId).doc(monthId).get();
    if (!snap.exists) return null;
    return MonthModel.fromFirestore(snap);
  }

  Future<MilkEntry?> getLastEntry(String userId) async {
    final snap = await _db
        .collectionGroup('entries')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return MilkEntry.fromFirestore(snap.docs.first);
  }
}
