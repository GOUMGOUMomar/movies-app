import 'package:hive_flutter/hive_flutter.dart';
import 'package:movie_database/objet/utilisateur.dart';

class NoterService {
  // Ouverture du box pour les notes de films
  Future<Box<double>> openNotesFilmsServiceBox() async {
    final userId = await Utilisateur.getUserId();
    if (userId == null) {
      throw Exception('Utilisateur non connecté');
    }
    // Utiliser l'ID utilisateur pour créer un nom de boîte unique
    return await Hive.openBox<double>('filmsNotes_$userId');
  }

  // Ouverture du box pour les notes de séries
  Future<Box<double>> openNotesSeriesServiceBox() async {
    final userId = await Utilisateur.getUserId();
    if (userId == null) {
      throw Exception('Utilisateur non connecté');
    }
    return await Hive.openBox<double>('serieNotes_$userId');
  }

  // Ajouter une note pour un film
  Future<void> ajouterNoteFilm(double note, int filmId) async {
    final box = await openNotesFilmsServiceBox();
    await box.put(filmId, note);
  }

  // Ajouter une note pour une série
  Future<void> ajouterNoteSerie(double note, int serieId) async {
    final box = await openNotesSeriesServiceBox();
    await box.put(serieId, note);
  }

  // Récupérer la note d'un film
  Future<double?> recupererNoteFilm(int filmId) async {
    final box = await openNotesFilmsServiceBox();
    return box.get(filmId); // Renvoie null si la clé n'existe pas
  }

  // Récupérer la note d'une série
  Future<double?> recupererNoteSerie(int serieId) async {
    final box = await openNotesSeriesServiceBox();
    return box.get(serieId); // Renvoie null si la clé n'existe pas
  }
}
