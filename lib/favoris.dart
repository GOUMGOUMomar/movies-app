import 'package:flutter/material.dart';
import 'package:movie_database/composants/favoritButton.dart';
import 'package:movie_database/services/propositons.dart';
import 'services/favorisFilmService.dart';
import 'services/favorisSerieService.dart';
import 'package:movie_database/objet/film.dart';
import 'package:movie_database/objet/serie.dart';
import 'api/api_service.dart';
import 'composants/afficherFilm.dart';
import 'composants/afficherSerie.dart';

class FavorisPage extends StatefulWidget {
  const FavorisPage({super.key});

  @override
  State<FavorisPage> createState() => _FavorisPageState();
}

class _FavorisPageState extends State<FavorisPage> {
  final FavorisFilmService favorisFilmService = FavorisFilmService();
  final FavorisSeriesService favorisSeriesService = FavorisSeriesService();
  final PropositonsService propositonsService = PropositonsService();

  Future<List<Film>>? filmsFavoris;
  Future<List<Serie>>? seriesFavoris;

  Set<int> favorisFilmsIds = {};
  Set<int> favorisSeriesIds = {};

  @override
  void initState() {
    super.initState();
    _chargerFavoris();
  }

  void _chargerFavoris() {
    setState(() {
      filmsFavoris = _obtenirFilmsFavoris();
      seriesFavoris = _obtenirSeriesFavoris();
    });
  }

  Future<List<Film>> _obtenirFilmsFavoris() async {
    final ids = await favorisFilmService.obtenirFavoris();
    favorisFilmsIds = ids.toSet();
    return fetchFilmsFavori(ids);
  }

  Future<List<Serie>> _obtenirSeriesFavoris() async {
    final ids = await favorisSeriesService.obtenirFavorisSeries();
    favorisSeriesIds = ids.toSet();
    return fetchSeriesFavori(ids);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favoris')),
      body: Center(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Vos Favoris',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: Future.wait([filmsFavoris!, seriesFavoris!]),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Erreur: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  } else {
                    final List<Film> films = snapshot.data![0];
                    final List<Serie> series = snapshot.data![1];

                    if (films.isEmpty && series.isEmpty) {
                      return const Center(
                        child: Text('Aucun favori pour le moment.'),
                      );
                    }
                    return ListView(
                      children: [
                        if (films.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              'Films Favoris',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          ...films.map((film) => ListTile(
                                leading: film.poster.isNotEmpty
                                    ? Image.network(film.poster)
                                    : Image.asset('images/posterdefaut.jpg'),
                                title: Text(film.titre),
                                subtitle: Text(film.dateSortie),
                                trailing: FavoriteButton(
                                  id: film.id,
                                  isFavoritedNotifier: ValueNotifier(
                                      favorisFilmsIds.contains(film.id)),
                                  onToggle: (isFavorited) async {
                                    List<String> genres =
                                        await fetchGenres(film.id, 'movie');
                                    if (isFavorited) {
                                      await favorisFilmService
                                          .ajouterFavori(film.id);
                                      await propositonsService
                                          .addOrUpdatePreferredGenres(genres);
                                      favorisFilmsIds.add(film.id);
                                    } else {
                                      await favorisFilmService
                                          .retirerFavori(film.id);
                                      await propositonsService
                                          .removePreferredGenres(genres);
                                      favorisFilmsIds.remove(film.id);
                                    }
                                  },
                                ),
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) =>
                                        FilmDetailsDialog(film: film),
                                  );
                                },
                              )),
                        ],
                        if (series.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              'Séries Favoris',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          ...series.map((serie) => ListTile(
                                leading: serie.poster.isNotEmpty
                                    ? Image.network(serie.poster)
                                    : Image.asset('images/posterdefaut.jpg'),
                                title: Text(serie.titre),
                                subtitle: Text(serie.dateSortie),
                                trailing: FavoriteButton(
                                  id: serie.id,
                                  isFavoritedNotifier: ValueNotifier(
                                      favorisSeriesIds.contains(serie.id)),
                                  onToggle: (isFavorited) async {
                                    List<String> genres =
                                        await fetchGenres(serie.id, 'movie');
                                    if (isFavorited) {
                                      await favorisSeriesService
                                          .ajouterSerieFavori(serie.id);
                                      await propositonsService
                                          .addOrUpdatePreferredGenres(genres);
                                      favorisSeriesIds.add(serie.id);
                                    } else {
                                      await favorisSeriesService
                                          .retirerSerieFavori(serie.id);
                                      await propositonsService
                                          .removePreferredGenres(genres);
                                      favorisSeriesIds.remove(serie.id);
                                    }
                                  },
                                ),
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) =>
                                        SerieDetailsDialog(serie: serie),
                                  );
                                },
                              )),
                        ],
                      ],
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
