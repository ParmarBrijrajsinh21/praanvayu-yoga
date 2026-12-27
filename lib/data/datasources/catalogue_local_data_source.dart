import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/yoga_class_model.dart';

class CatalogueLocalDataSource {
  static const String cacheKey = 'cached_yoga_classes';

  final SharedPreferences preferences;

  CatalogueLocalDataSource({required this.preferences});

  Future<void> saveClasses(List<YogaClassModel> classes) async {
    final jsonList = classes.map((item) => item.toJson()).toList();

    await preferences.setString(cacheKey, jsonEncode(jsonList));
  }

  List<YogaClassModel> getCachedClasses() {
    final savedData = preferences.getString(cacheKey);

    if (savedData == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(savedData);

    return decoded
        .map((item) => YogaClassModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> clearCache() async {
    await preferences.remove(cacheKey);
  }
}
