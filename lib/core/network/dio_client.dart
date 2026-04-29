import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/core/network/interceptors/auth_interceptor.dart';
import 'package:unirate/core/network/interceptors/error_interceptor.dart';
import 'package:unirate/core/network/interceptors/logging_interceptor.dart';

/// Factory that builds a pre‑configured [Dio] instance for a given [baseUrl].
Dio buildDio({
  required String baseUrl,
  bool attachAuth = false,
  FirebaseAuth? auth,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
    ),
  );

  // Order matters: logging → auth → error
  dio.interceptors.addAll([
    LoggingInterceptor(),
    if (attachAuth && auth != null) AuthInterceptor(auth),
    ErrorInterceptor(),
  ]);

  return dio;
}

// ── Riverpod providers ────────────────────────────────────────────────────

/// Dio instance for the Hipolabs Universities API.
final universitiesDioProvider = Provider<Dio>((ref) {
  return buildDio(baseUrl: ApiConstants.hipilabsBaseUrl);
});

/// Dio instance for the OpenCage Geocoder API (auth token added at call‑site).
final openCageDioProvider = Provider<Dio>((ref) {
  return buildDio(baseUrl: ApiConstants.openCageBaseUrl);
});
