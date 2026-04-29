import 'package:hive_flutter/hive_flutter.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/features/universities/data/models/university_model.dart';

/// Central Hive registration point. Called once in main() before runApp().
abstract final class HiveService {
  static Future<void> registerAdapters() async {
    // Register all Hive type adapters here
    if (!Hive.isAdapterRegistered(UniversityModelAdapter().typeId)) {
      Hive.registerAdapter(UniversityModelAdapter());
    }

    // Open boxes upfront so they're ready when providers first read them
    await Future.wait([
      Hive.openBox<UniversityModel>(HiveBoxes.universities),
      Hive.openBox<dynamic>(HiveBoxes.settings),
    ]);
  }
}
