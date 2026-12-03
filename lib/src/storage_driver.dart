import 'log_model.dart';

abstract class StorageDriver {
  Future<bool> store(LogModel log);

  Future<bool> storeLogs(List<LogModel> logs);

  Future<List<LogModel>> getLogs() async => [];
}
