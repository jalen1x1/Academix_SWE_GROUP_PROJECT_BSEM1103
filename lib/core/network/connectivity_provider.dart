import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final connectivityProvider = StreamProvider<bool>((ref) {
  return Connectivity().onConnectivityChanged.map(
        (statuses) => statuses.isNotEmpty &&
            !statuses.every((status) => status == ConnectivityResult.none),
      );
});
