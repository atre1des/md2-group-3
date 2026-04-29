import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unirate/app.dart';
import 'package:unirate/core/config/app_config.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/core/services/data_seeder.dart';
import 'package:unirate/core/storage/hive_service.dart';
import 'package:unirate/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase — must init before any Firestore/Auth call
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Hive local cache
  await Hive.initFlutter();
  await HiveService.registerAdapters();

  // Seed curated professors into Firestore on first launch (idempotent).
  await seedProfessors(FirebaseFirestore.instance);

  // Seed API keys into secure storage on first launch.
  // After this point the app reads them exclusively from secure storage —
  // the compile-time constant in AppConfig is only the bootstrap source.
  await _seedApiKeys();

  runApp(
    // ProviderScope wraps the entire tree — required by Riverpod
    const ProviderScope(child: UniRateApp()),
  );
}

Future<void> _seedApiKeys() async {
  const storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  // Only write if not already stored (preserve any user-set override)
  final existing = await storage.read(key: SecureStorageKeys.openCageApiKey);
  if (existing == null && AppConfig.openCageApiKey.isNotEmpty) {
    await storage.write(
      key: SecureStorageKeys.openCageApiKey,
      value: AppConfig.openCageApiKey,
    );
  }
}
