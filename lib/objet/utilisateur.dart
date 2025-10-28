import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'utilisateur.g.dart'; // Génération de l'adaptateur

// Utilisation de Hive pour l'objet Utilisateur, comme ça un adpatateur
// sera automatiquemnt crée afin de sauvgarder les utilisateur dans un box de Hive

@HiveType(typeId: 1) // ID unique pour cette classe
class Utilisateur {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String username;

  @HiveField(2)
  final String email;

  @HiveField(3)
  final String mdp;

  @HiveField(4)
  final int age;

  Utilisateur({
    required this.id,
    required this.username,
    required this.email,
    required this.mdp,
    required this.age,
  });

  // Méthode toMap pour éventuellement convertir l'objet en Map si besoin
  Map<String, Object?> toMap() {
    return {
      'username': username,
      'email': email,
      'mdp': mdp,
      'age': age,
    };
  }

  // Sauvgarder les info de l'utilisatuer connecté en shared preferences (comme la session en web)
  Future<void> saveUserSession(Utilisateur utilisateur) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('utilisateur_id', utilisateur.id);
    await prefs.setString('username', utilisateur.username);
    await prefs.setString('email', utilisateur.email);
    await prefs.setInt('age', utilisateur.age);
  }

  // Récupérer les info de l'utilisatuer connecté de shared preferences
  static Future<Utilisateur?> getUserSession() async {
    final prefs = await SharedPreferences.getInstance();

    int? id = prefs.getInt('utilisateur_id');
    String? username = prefs.getString('username');
    String? email = prefs.getString('email');
    int? age = prefs.getInt('age');

    if (id != null && username != null && email != null && age != null) {
      return Utilisateur(
        id: id,
        username: username,
        email: email,
        mdp: '',
        age: age,
      );
    }
    return null;
  }

  // Supprimer les info de l'utilisatuer connecté de shared preferences
  static Future<void> clearUserSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('utilisateur_id');
    await prefs.remove('username');
    await prefs.remove('email');
    await prefs.remove('age');
  }

  // Obtenir l'ID de l'utilisateur depuis SharedPreferences
  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('utilisateur_id');
  }

  static String crypterMdp(String mdp) {
    final bytes = utf8.encode(mdp); // Convertit le mot de passe en bytes
    final digest = sha256.convert(bytes); // Applique SHA-256
    return digest.toString(); // Retourne le hachage sous forme de chaîne
  }

  @override
  String toString() {
    return 'Utilisateur{username: $username, email: $email, mdp : ****, age: $age}';
  }
}
