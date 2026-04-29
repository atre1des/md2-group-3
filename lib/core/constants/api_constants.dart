abstract final class ApiConstants {
  // Hipolabs Universities API (primary)
  static const String hipilabsBaseUrl = 'http://universities.hipolabs.com';
  static const String universitiesSearch = '/search';

  // OpenCage Geocoder API (secondary — reverse geocoding)
  // Key is injected at runtime from flutter_secure_storage / env; never hardcoded.
  static const String openCageBaseUrl = 'https://api.opencagedata.com/geocode/v1';
  static const String openCageGeocode = '/json';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 20);

  // Pagination
  static const int defaultPageSize = 20;
}

abstract final class FirestoreCollections {
  static const String users = 'users';
  static const String teachers = 'teachers';
  static const String courses = 'courses';
  static const String reviews = 'reviews';
  static const String universities = 'universities'; // cached / user-saved
}

abstract final class HiveBoxes {
  static const String universities = 'universities_box';
  static const String settings = 'settings_box';
}

abstract final class SecureStorageKeys {
  static const String openCageApiKey = 'open_cage_api_key';
}
