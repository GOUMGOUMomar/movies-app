import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class ConfigService {
  static String? apiKey;

  static Future<void> loadConfig() async {
    try {
      final jsonString = await rootBundle.loadString('config.json');
      final jsonData = json.decode(jsonString);
      apiKey = jsonData['api_key'];
    } catch (e) {
      print('Erreur lors du chargement de la configuration : $e');
    }
  }
}
