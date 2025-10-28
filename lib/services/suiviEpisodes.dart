import 'package:hive_flutter/hive_flutter.dart';
import 'package:movie_database/objet/utilisateur.dart';

class SuiviepisodesService {
  Future<Box<int>> openSuiviepisodesServiceBox() async {
    final userId = await Utilisateur.getUserId();
    if (userId == null) {
      throw Exception('Utilisateur non connecté');
    }
    // Utiliser l'ID utilisateur pour créer un nom de boîte unique
    return await Hive.openBox<int>('episodesStates_$userId');
  }

  Future<void> marquerEpisodeCommeVu(int episodeId, int serieId) async {
    final box = await openSuiviepisodesServiceBox();
    if (!box.containsKey(episodeId)) {
      await box.put(episodeId, serieId);
    }
  }

  Future<void> retirerEpisodeSuivi(int episodeId) async {
    final box = await openSuiviepisodesServiceBox();
    if (box.containsKey(episodeId)) {
      await box.delete(episodeId);
    }
  }

  Future<bool> estEpisodeVu(int episodeId) async {
    final box = await openSuiviepisodesServiceBox();
    return box.containsKey(episodeId);
  }

  Future<List<int>> obtenirEpisodesVusPourSerie(int serieId) async {
    final box = await openSuiviepisodesServiceBox();
    // Filtrer les épisodes dont la valeur (ID de la série) correspond à `serieId`
    return box.keys
        .where((episodeId) => box.get(episodeId) == serieId)
        .cast<int>()
        .toList();
  }
}
