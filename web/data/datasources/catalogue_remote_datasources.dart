import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/yoga_class_model.dart';

class CatalogueRemoteDataSource {
  final http.Client client;

  CatalogueRemoteDataSource(this.client);

  Future<List<YogaClassModel>> fetchCatalogue(String url) async {
    final response = await client
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 3));

    if (response.statusCode == 404) {
      throw Exception('Catalogue not found (error 404)');
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to load catalogue');
    }

    final List<dynamic> data = jsonDecode(response.body);

    return data
        .map((item) => YogaClassModel.fromJson(item))
        .toList();
  }
}