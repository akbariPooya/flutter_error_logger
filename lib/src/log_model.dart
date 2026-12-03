import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:system_info2/system_info2.dart';

import 'custom_stack_trace.dart';

class LogModel {
  late final DateTime dateTime;
  late final String title;
  final String? message;
  final Object? exception;
  final StackTrace? stackTrace;
  late final String? deviceId;
  late final bool isDebugMode;

  late final String model;
  late final String brand;
  late final String os;
  late final String osVersion;
  late final int? sdkInt;
  late final double? displayHeightPx;
  late final double? displayWidthPx;

  late final int? totalPhysicalMemory;
  late final int? freePhysicalMemory;
  late final int? totalVirtualMemory;
  late final int? freeVirtualMemory;

  bool hasInternet = false;
  late final String? connectionType;

  String errorCode;
  int? userId;

  String appVersion;
  List<String>? tags;

  LogModel({
    required this.dateTime,
    required this.title,
    required this.message,
    required this.appVersion,
    this.exception,
    this.stackTrace,
    required this.model,
    required this.brand,
    required this.os,
    required this.osVersion,
    required this.errorCode,
    required this.isDebugMode,
    this.sdkInt,
    this.displayHeightPx,
    this.displayWidthPx,
    required this.totalPhysicalMemory,
    required this.freePhysicalMemory,
    this.totalVirtualMemory,
    this.freeVirtualMemory,
    required this.hasInternet,
    this.connectionType,
    this.userId,
    this.tags,
  });

  LogModel._internal(
    this.dateTime,
    this.title,
    this.message,
    this.exception,
    this.stackTrace,
    this.errorCode,
    this.userId,
    this.appVersion,
    this.isDebugMode,
    this.tags,
  );

  static Future<LogModel> build({
    required String title,
    required String message,
    required String appVersion,
    required bool isDebugMode,
    List<String>? tags,
    String? errorCode,
    Object? exception,
    StackTrace? stackTrace,
    DateTime? dateTime,
    int? userId,
  }) async {
    final model = LogModel._internal(
      dateTime ?? DateTime.now().toUtc(),
      title,
      message,
      exception,
      stackTrace,
      errorCode ?? LogModel.generateErrorCode(),
      userId,
      appVersion,
      isDebugMode,
      tags,
    );

    await model._getDeviceInfo();

    await model._getSystemInfo();

    await model._getNetwork();
    await model._getDeviceId();

    return model;
  }

  Future<void> _getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      brand = androidInfo.brand;
      model = androidInfo.model;
      os = "Android";
      osVersion = androidInfo.version.release;
      sdkInt = androidInfo.version.sdkInt;
      displayHeightPx = null;
      displayWidthPx = null;
    }

    if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      brand = "Apple";
      model = iosInfo.name;
      os = "ios";
      osVersion = iosInfo.systemVersion;
      sdkInt = null;
      displayHeightPx = null;
      displayWidthPx = null;
    }
  }

  Future<void> _getSystemInfo() async {
    try {
      totalPhysicalMemory = SysInfo.getTotalPhysicalMemory();
      totalVirtualMemory = SysInfo.getTotalVirtualMemory();
    } catch (e) {
      totalVirtualMemory = null;
      totalPhysicalMemory = null;
    }
    try {
      freePhysicalMemory = SysInfo.getFreePhysicalMemory();
      freeVirtualMemory = SysInfo.getFreeVirtualMemory();
    } catch (e) {
      freeVirtualMemory = null;
      freePhysicalMemory = null;
    }
  }

  Future<void> _getNetwork() async {
    final results = await Connectivity().checkConnectivity();

    hasInternet = results.any(
      (result) => result != ConnectivityResult.none,
    );

    connectionType = results
        .where((result) => result != ConnectivityResult.none)
        .map((result) => switch (result) {
              ConnectivityResult.wifi => 'WiFi',
              ConnectivityResult.mobile => 'Mobile Data',
              ConnectivityResult.ethernet => 'Ethernet',
              ConnectivityResult.vpn => 'VPN',
              ConnectivityResult.bluetooth => 'Bluetooth',
              ConnectivityResult.satellite => 'Satellite',
              ConnectivityResult.other => 'Other',
              ConnectivityResult.none => 'None',
            })
        .join(', ');

    if (connectionType?.isEmpty ?? true) {
      connectionType = 'None';
    }
  }

  Future<void> _getDeviceId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      deviceId = iosDeviceInfo.identifierForVendor;
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      deviceId = androidDeviceInfo.id;
    } else {
      deviceId = null;
      throw Exception("Only support Android and ios platforms");
    }
  }

  String get deviceInfoStr {
    if (Platform.isAndroid) {
      return "$brand $model $os $osVersion(adk:$sdkInt) display: $displayWidthPx×$displayHeightPx";
    }
    if (Platform.isIOS) {
      return "$brand $model $os $osVersion";
    }
    throw Exception("Only support Android and ios platforms");
  }

  String? get totalPhysicalMemoryStr {
    if (totalPhysicalMemory == null) return null;

    return "${totalPhysicalMemory! ~/ (1024 * 1024)} MB";
  }

  String? get freePhysicalMemoryStr {
    if (freePhysicalMemory == null) return null;

    return "${freePhysicalMemory! ~/ (1024 * 1024)} MB";
  }

  String? get totalVirtualMemoryStr {
    if (totalVirtualMemory == null) return null;

    return "${totalVirtualMemory! ~/ (1024 * 1024)} MB";
  }

  String? get freeVirtualMemoryStr {
    if (freeVirtualMemory == null) return null;

    return "${freeVirtualMemory! ~/ (1024 * 1024)} MB";
  }

  String? get systemInfoStr {
    if (totalPhysicalMemory == null || freePhysicalMemory == null) {
      return null;
    }

    if (totalVirtualMemory != null && freeVirtualMemory != null) {
      return "free $freePhysicalMemory + (virtual: $freeVirtualMemoryStr) / total $totalPhysicalMemory + (virtual: $totalVirtualMemoryStr)";
    }
    return "free $freePhysicalMemory / total $totalPhysicalMemory";
  }

  String get networkInfoStr =>
      "Connection Internet: ${hasInternet ? "Yes" : "No"} ,  $connectionType";

  String toJson() {
    return jsonEncode(toMap());
  }

  Map<String, dynamic> toMap() {
    return {
      "userId": userId,
      "dateTime": dateTime.toIso8601String(),
      "title": title,
      "message": message,
      "model": model,
      "brand": brand,
      "os": os,
      "osVersion": osVersion,
      "sdkInt": sdkInt,
      "displayHeightPx": displayHeightPx,
      "displayWidthPx": displayWidthPx,
      "totalPhysicalMemory": totalPhysicalMemory,
      "freePhysicalMemory": freePhysicalMemory,
      "totalVirtualMemory": totalVirtualMemory,
      "freeVirtualMemory": freeVirtualMemory,
      "hasInternet": hasInternet,
      "connectionType": connectionType,
      "exception": exception?.toString(),
      "stackTrace": stackTrace.toString().split("\n"),
      "appVersion": appVersion,
      "errorCode": errorCode,
      "isDebugMode": isDebugMode,
      "tags": tags == null ? null : jsonEncode(tags),
    };
  }

  static LogModel fromJson(String json) {
    final data = jsonDecode(json);
    return LogModel(
      dateTime: DateTime.parse(data['dateTime']),
      title: data['title'],
      message: data['message'],
      connectionType: data['connectionType'],
      exception: data['exception'] != null ? Exception(data['exception']) : null,
      stackTrace: data['stackTrace'] != null
          ? CustomStackTrace.fromStackTraceListString(data['stackTrace'])
          : null,
      displayHeightPx: data['displayHeightPx'],
      displayWidthPx: data['displayWidthPx'],
      freeVirtualMemory: data['freeVirtualMemory'],
      totalVirtualMemory: data['totalVirtualMemory'],
      sdkInt: data['sdkInt'],
      model: data['model'],
      brand: data['brand'],
      os: data['os'],
      osVersion: data['osVersion'],
      totalPhysicalMemory: data['totalPhysicalMemory'],
      freePhysicalMemory: data['freePhysicalMemory'],
      hasInternet: data['hasInternet'],
      errorCode: data['errorCode'],
      userId: data['userId'],
      appVersion: data['appVersion'],
      isDebugMode: data['isDebugMode'],
    );
  }

  static String generateErrorCode() {
    final errorDateTime = DateTime.now().toUtc();
    return errorDateTime.microsecondsSinceEpoch.toString();
  }
}
