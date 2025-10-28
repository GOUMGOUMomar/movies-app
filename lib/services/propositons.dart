import 'package:hive_flutter/hive_flutter.dart';
import 'package:movie_database/objet/utilisateur.dart';

class PropositonsService {
  // Ouverture de la boîte Hive pour stocker les genres avec leur comptage
  Future<Box<int>> openPropositonsServiceBox() async {
    final userId = await Utilisateur.getUserId();
    if (userId == null) {
      throw Exception('Utilisateur non connecté');
    }
    // Utiliser l'ID utilisateur pour créer un nom de boîte unique
    return await Hive.openBox<int>('preferredGenresCount_$userId');
  }

  // Sauvgarder les id de genres
  Future<void> SaveGenresBox(Map<String, int> genres) async {
    final box = await Hive.openBox<Map<String, int>>('genres');
    await box.put('genresMap', genres);
  }

  Future<Map<String, int>> getGenresFromHive() async {
    final box = await Hive.openBox<int>('genres');
    return box.toMap().map((key, value) => MapEntry(key, value));
  }

  // Ajouter ou mettre à jour plusieurs genres
  Future<void> addOrUpdatePreferredGenres(List<String> genres) async {
    final box = await openPropositonsServiceBox();

    for (var genre in genres) {
      if (box.containsKey(genre)) {
        // Si la clé existe, on incrémente sa valeur
        final currentCount = box.get(genre);
        await box.put(genre, currentCount! + 1);
      } else {
        // Si la clé n'existe pas, on l'ajoute avec la valeur 1
        await box.put(genre, 1);
      }
    }
  }

// Supprimer les genres si leur valeur est 0
  Future<void> removePreferredGenresIfZero(String genre) async {
    final box = await openPropositonsServiceBox();

    final currentCount = box.get(genre, defaultValue: 0);

    if (currentCount == 0) {
      await box.delete(genre); // Si la valeur est 0, on supprime la clé
    }
  }

  // Supprimer ou décrémenter un genre préféré
  // Supprimer un genre ou décrémenter le comptage pour une liste de genres
  Future<void> removePreferredGenres(List<String> genres) async {
    final box = await openPropositonsServiceBox();

    for (var genre in genres) {
      final currentCount = box.get(genre, defaultValue: 0);

      if (currentCount! > 1) {
        // Décrémente le comptage pour ce genre
        await box.put(genre, currentCount - 1);
      }

      // Vérifier si la valeur est maintenant 0 et supprimer si nécessaire
      await removePreferredGenresIfZero(genre);
    }
  }

  // Récupérer le nombre d'éléments pour un genre donné
  Future<int?> getPreferredGenreCount(String genre) async {
    final box = await openPropositonsServiceBox();
    return box.get(genre,
        defaultValue: 0); // Retourne le comptage actuel du genre
  }

  // Récupérer tous les genres avec leur comptage dans un ordre décroissant
  Future<Map<String, int>> getAllPreferredGenres() async {
    final box = await openPropositonsServiceBox();

    // Récupérer les entrées du Map
    var genresMap =
        box.toMap().map((key, value) => MapEntry(key as String, value as int));

    // Trier les entrées par valeur de manière décroissante
    var sortedGenres = Map.fromEntries(
      genresMap.entries.toList()
        ..sort((entry1, entry2) =>
            entry2.value.compareTo(entry1.value)), // tri décroissant
    );
    return sortedGenres;
  }

  // Fonction pour proposer des séries basées sur les genres préférés
  Future<List<String>> getProposalsBasedOnFavorites() async {
    final preferredGenres = await getAllPreferredGenres();

    if (preferredGenres.isEmpty) {
      return []; // Si l'utilisateur n'a pas de genre préféré, aucune proposition
    }

    // Exemple de logique de proposition : en fonction du genre préféré, proposer des séries
    List<String> proposals = [];

    preferredGenres.forEach((genre, count) {
      // Ajouter des propositions en fonction du genre et du comptage
      if (genre == 'Action' && count > 0) {
        proposals.add('Proposition Action - $count films/séries');
      } else if (genre == 'Comédie' && count > 0) {
        proposals.add('Proposition Comédie - $count films/séries');
      }
      // Ajoute d'autres genres et logiques de proposition ici
    });

    return proposals;
  }
}
