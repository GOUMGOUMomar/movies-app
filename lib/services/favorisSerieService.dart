import 'package:hive_flutter/hive_flutter.dart';
import 'package:movie_database/objet/utilisateur.dart';

class FavorisSeriesService {
  Future<Box<int>> openFavorisSeriesBox() async {
    final userId = await Utilisateur.getUserId();
    if (userId == null) {
      throw Exception('Utilisateur non connecté');
    }
    // Utiliser l'ID utilisateur pour créer un nom de boîte unique
    return await Hive.openBox<int>('favorisSeriesIds_$userId');
  }

  Future<void> ajouterSerieFavori(int serieId) async {
    final box = await openFavorisSeriesBox();
    if (!box.containsKey(serieId)) {
      await box.put(serieId, serieId);
    }
  }

  Future<void> retirerSerieFavori(int serieId) async {
    final box = await openFavorisSeriesBox();
    await box.delete(serieId);
  }

  Future<bool> estDansLesFavorisSeries(int serieId) async {
    final box = await openFavorisSeriesBox();
    return box.containsKey(serieId);
  }

  Future<List<int>> obtenirFavorisSeries() async {
    final box = await openFavorisSeriesBox();
    return box.keys.cast<int>().toList();
  }
}
