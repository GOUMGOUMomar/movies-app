// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:movie_database/composants/favoritButton.dart';
import 'package:movie_database/composants/genericFutureBuilder.dart';
import 'package:movie_database/objet/film.dart';
import 'package:movie_database/objet/serie.dart';
import 'package:movie_database/services/favorisFilmService.dart';
import 'package:movie_database/services/favorisSerieService.dart';
import 'package:movie_database/services/propositons.dart';
import 'api/api_service.dart';
import 'composants/afficherFilm.dart';
import 'composants/afficherSerie.dart';

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  Future<List<Film>>? filmsProposes;
  Future<List<Serie>>? seriesProposees;
  Future<List<Film>>? filmsPopulaires;
  Future<List<Serie>>? seriesPopulaires;
  final FavorisFilmService favorisFilmService = FavorisFilmService();
  final FavorisSeriesService favorisSeriesService = FavorisSeriesService();
  final PropositonsService propositonsService = PropositonsService();
  Map<String, int> genresDeAPi = {};

  Map<int, int> genreFiltre = {};
  Set<int> favorisFilmsIds = {};
  Set<int> favorisSeriesIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initialiserDonnees();
    _chargerFavoris();
  }

  Future<void> _chargerContenus() async {
    List<List<dynamic>> recommendations =
        await fetchFilmsSerieRecommande(genreFiltre);
    setState(() {
      filmsProposes = Future.value(recommendations[0] as List<Film>);
      seriesProposees = Future.value(recommendations[1] as List<Serie>);
      filmsPopulaires = fetchFilmsPopulair();
      seriesPopulaires = fetchSeriesPopulair();
    });
  }

  void _chargerFavoris() async {
    final favorisFilms = await favorisFilmService.obtenirFavoris();
    final favorisSeries = await favorisSeriesService.obtenirFavorisSeries();
    setState(() {
      favorisFilmsIds = favorisFilms.toSet();
      favorisSeriesIds = favorisSeries.toSet();
    });
  }

  Future<void> _SaveGenreBox() async {
    await propositonsService.SaveGenresBox(genresDeAPi);
  }

  Future<void> _getGenrsMap() async {
    // Vérifier si genresDeAPi est déjà dans Hive
    genresDeAPi = await propositonsService.getGenresFromHive();

    if (genresDeAPi.isEmpty) {
      // Si genresDeAPi est vide, on doit faire l'appel API pour récupérer les genres
      genresDeAPi = await getGenresMap();

      // Sauvegarder genresDeAPi dans Hive
      _SaveGenreBox();
    }
  }

  Future<void> _initialiserDonnees() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await _getGenrsMap();
      await _filtreIds();
      await _chargerContenus();
    } catch (e) {
      print("Erreur lors de l'initialisation des données: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _filtreIds() async {
    Map<String, int> sortedGenres =
        await propositonsService.getAllPreferredGenres();
    for (var genreName in sortedGenres.keys) {
      if (genresDeAPi.containsKey(genreName)) {
        // Récupérer l'ID du genre
        int genreId = genresDeAPi[genreName]!;
        // Ajouter l'ID du genre et son nombre de préférences
        genreFiltre[genreId] = sortedGenres[genreName]!;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Page d\'Accueil')),
      body: Center(
        child: ListView(
          children: [
            // les deux prochaines séctions sont pour les films et les séries proposé pour l'utilisateur selon
            // ces favoris
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Films Pour Vous !',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            // Ici on utilise le widget (composant) GenericFutureBuilder pour éviter la répition de code
            GenericFutureBuilder<Film>(
              future: filmsProposes,
              itemBuilder: (film) => ListTile(
                leading: film.poster.isNotEmpty
                    ? Image.network(film.poster)
                    : Image.asset('images/posterdefaut.jpg'),
                title: Text(film.titre),
                subtitle: Text(film.dateSortie),
                trailing: FavoriteButton(
                  id: film.id,
                  isFavoritedNotifier:
                      ValueNotifier(favorisFilmsIds.contains(film.id)),
                  onToggle: (isFavorited) async {
                    List<String> genres = await fetchGenres(film.id, 'movie');
                    if (isFavorited) {
                      await favorisFilmService.ajouterFavori(film.id);
                      await propositonsService
                          .addOrUpdatePreferredGenres(genres);
                      favorisFilmsIds.add(film.id);
                    } else {
                      await favorisFilmService.retirerFavori(film.id);
                      await propositonsService.removePreferredGenres(genres);
                      favorisFilmsIds.remove(film.id);
                    }
                  },
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => FilmDetailsDialog(film: film),
                  );
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Séries Pour Vous !',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            GenericFutureBuilder<Serie>(
              future: seriesProposees,
              itemBuilder: (serie) => ListTile(
                leading: serie.poster.isNotEmpty
                    ? Image.network(serie.poster)
                    : Image.asset('images/posterdefaut.jpg'),
                title: Text(serie.titre),
                subtitle: Text(serie.dateSortie),
                trailing: FavoriteButton(
                  id: serie.id,
                  isFavoritedNotifier:
                      ValueNotifier(favorisSeriesIds.contains(serie.id)),
                  onToggle: (isFavorited) async {
                    List<String> genres = await fetchGenres(serie.id, 'movie');
                    if (isFavorited) {
                      await favorisSeriesService.ajouterSerieFavori(serie.id);
                      await propositonsService
                          .addOrUpdatePreferredGenres(genres);
                      favorisSeriesIds.add(serie.id);
                    } else {
                      await favorisSeriesService.retirerSerieFavori(serie.id);
                      await propositonsService.removePreferredGenres(genres);
                      favorisSeriesIds.remove(serie.id);
                    }
                  },
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => SerieDetailsDialog(serie: serie),
                  );
                },
              ),
            ),

            // les deux prochaines séctions sont pour les films et les séries populaires proposé par l'API
            // Films populaires
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Films Populaires !',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            GenericFutureBuilder<Film>(
              future: filmsPopulaires,
              itemBuilder: (film) => ListTile(
                leading: film.poster.isNotEmpty
                    ? Image.network(film.poster)
                    : Image.asset('images/posterdefaut.jpg'),
                title: Text(film.titre),
                subtitle: Text(film.dateSortie),
                trailing: FavoriteButton(
                  id: film.id,
                  isFavoritedNotifier:
                      ValueNotifier(favorisFilmsIds.contains(film.id)),
                  onToggle: (isFavorited) async {
                    List<String> genres = await fetchGenres(film.id, 'movie');
                    if (isFavorited) {
                      await favorisFilmService.ajouterFavori(film.id);
                      await propositonsService
                          .addOrUpdatePreferredGenres(genres);
                      favorisFilmsIds.add(film.id);
                    } else {
                      await favorisFilmService.retirerFavori(film.id);
                      await propositonsService.removePreferredGenres(genres);
                      favorisFilmsIds.remove(film.id);
                    }
                  },
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => FilmDetailsDialog(film: film),
                  );
                },
              ),
            ),

            //Séries populaires
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Séries Populaires !',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            GenericFutureBuilder<Serie>(
              future: seriesPopulaires,
              itemBuilder: (serie) => ListTile(
                leading: serie.poster.isNotEmpty
                    ? Image.network(serie.poster)
                    : Image.asset('images/posterdefaut.jpg'),
                title: Text(serie.titre),
                subtitle: Text(serie.dateSortie),
                trailing: FavoriteButton(
                  id: serie.id,
                  isFavoritedNotifier:
                      ValueNotifier(favorisSeriesIds.contains(serie.id)),
                  onToggle: (isFavorited) async {
                    List<String> genres = await fetchGenres(serie.id, 'movie');
                    if (isFavorited) {
                      await favorisSeriesService.ajouterSerieFavori(serie.id);
                      await propositonsService
                          .addOrUpdatePreferredGenres(genres);
                      favorisSeriesIds.add(serie.id);
                    } else {
                      await favorisSeriesService.retirerSerieFavori(serie.id);
                      await propositonsService.removePreferredGenres(genres);
                      favorisSeriesIds.remove(serie.id);
                    }
                  },
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => SerieDetailsDialog(serie: serie),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
