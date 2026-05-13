import 'dart:async';
import 'package:flutter/material.dart';
import 'dose_repository.dart';

class SyncService {
  Timer? _timer;

  void startPeriodicSync() {
    _timer = Timer.periodic(const Duration(minutes: 5), (_) async {
      if (await DoseRepository().isOnline()) {
        await DoseRepository().syncPendingLogs();
      }
    });
  }

  void stopSync() {
    _timer?.cancel();
  }

  void dispose() {
    stopSync();
  }
}