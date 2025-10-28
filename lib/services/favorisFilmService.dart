import 'package:hive_flutter/hive_flutter.dart';
import 'package:movie_database/objet/utilisateur.dart';

class FavorisFilmService {
  // Ouvrir une boîte unique pour chaque utilisateur
  Future<Box<int>> openFavorisBox() async {
    final userId = await Utilisateur.getUserId();
    if (userId == null) {
      throw Exception('Utilisateur non connecté');
    }
    return await Hive.openBox<int>('favorisIds_$userId');
  }

  // Ajouter un film aux favoris
  Future<void> ajouterFavori(int filmId) async {
    final box = await openFavorisBox();
    if (!box.containsKey(filmId)) {
      await box.put(filmId, filmId);
    }
  }

  // Retirer un film des favoris
  Future<void> retirerFavori(int filmId) async {
    final box = await openFavorisBox();
    await box.delete(filmId);
  }

  // Vérifier si un film est dans les favoris
  Future<bool> estDansLesFavoris(int filmId) async {
    final box = await openFavorisBox();
    return box.containsKey(filmId);
  }

  // Obtenir la liste des films favoris
  Future<List<int>> obtenirFavoris() async {
    final box = await openFavorisBox();
    return box.keys.cast<int>().toList();
  }
}
