import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/yoga_class_model.dart';

class CatalogueRemoteDataSource {
  final http.Client client;
  final String catalogueUrl;

  CatalogueRemoteDataSource({required this.client, required this.catalogueUrl});

  Future<List<YogaClassModel>> getYogaClasses() async {
    final response = await client
        .get(Uri.parse(catalogueUrl))
        .timeout(const Duration(seconds: 3));

    if (response.statusCode != 200) {
      throw Exception('Failed to load yoga classes');
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    final List<dynamic> classes = data['classes'] as List<dynamic>;

    return classes
        .map((item) => YogaClassModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
