import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferencesAsync>((ref) {
  throw StateError('SharedPreferencesAsync must be initialized in main');
});
