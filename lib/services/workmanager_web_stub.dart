// Заглушка для веб-версии
class Workmanager {
  Future<void> initialize(Function? callbackDispatcher) async {}
  Future<void> registerPeriodicTask(
    String uniqueName,
    String taskName, {
    Duration? frequency,
    Duration? initialDelay,
    Map<String, dynamic>? inputData,
    Constraints? constraints,
  }) async {}
  Future<void> executeTask(
    Function callback,
  ) async {
    return Future.value();
  }
}

class Constraints {
  const Constraints({
    this.networkType,
    this.requiresBatteryNotLow,
    this.requiresCharging,
    this.requiresDeviceIdle,
    this.requiresStorageNotLow,
  });

  final dynamic networkType;
  final bool? requiresBatteryNotLow;
  final bool? requiresCharging;
  final bool? requiresDeviceIdle;
  final bool? requiresStorageNotLow;
}

class NetworkType {
  static const notRequired = 0;
}
