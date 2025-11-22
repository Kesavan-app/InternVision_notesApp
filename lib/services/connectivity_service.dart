import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final _connectivity = Connectivity();
  StreamController<bool> onlineController = StreamController.broadcast();

  ConnectivityService() {
    _connectivity.onConnectivityChanged.listen((result) {
      final online = result != ConnectivityResult.none;
      onlineController.add(online);
    });
  }

  Stream<bool> get onStatusChange => onlineController.stream;
}
