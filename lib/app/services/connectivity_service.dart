import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  final RxBool isConnected = true.obs;

  late final StreamSubscription<List<ConnectivityResult>> _subscription;

  @override
  void onInit() {
    super.onInit();
    _checkConnection();
    _subscription = Connectivity()
        .onConnectivityChanged
        .listen(_onConnectivityChanged);
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
      isConnected.value = false;
    } else {
      _verifyInternet();
    }
  }

  Future<void> _checkConnection() async {
    final results = await Connectivity().checkConnectivity();
    if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
      isConnected.value = false;
    } else {
      await _verifyInternet();
    }
  }

  // Verifies actual internet reachability beyond just having a network interface.
  Future<void> _verifyInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      isConnected.value =
          result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      isConnected.value = false;
    }
  }

  Future<void> checkConnectivity() => _checkConnection();

  @override
  void onClose() {
    _subscription.cancel();
    super.onClose();
  }
}
