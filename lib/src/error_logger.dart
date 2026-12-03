library;

import 'helper.dart';
import 'log_local_storage.dart';
import 'log_model.dart';
import 'storage_driver.dart';

class ErrorLogger {
  StorageDriver storageDriver;
  late final LogLocalStorage? _logLocalStorage;
  final bool backupFailure;

  ErrorLogger(this.storageDriver, {this.backupFailure = true}) {
    _logLocalStorage = backupFailure ? LogLocalStorage() : null;
    packageLog("_logLocalStorage is null: ${_logLocalStorage == null}", "ErrorLogger");
  }

  Future<bool> log(LogModel logModel) async {
    final result = await storageDriver.store(logModel);
    if (result) return result;
    return (await _logLocalStorage?.store(logModel)) ?? result;
  }

  Future<void> storeFailureLogs() async {
    packageLog("start", "ErrorLogger.storeFailureLogs");

    final logs = await _logLocalStorage?.getLogs() ?? [];

    packageLog("logs length: ${logs.length}", "ErrorLogger.storeFailureLogs");

    if (logs.isEmpty) return;

    final result = await storageDriver.storeLogs(logs);

    packageLog("end result=$result", "ErrorLogger.storeFailureLogs");

    if (result) {
      _logLocalStorage?.truncate();
      packageLog("_logLocalStorage.truncate", "ErrorLogger.storeFailureLogs");
    }
  }
}
