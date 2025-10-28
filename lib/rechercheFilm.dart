import 'package:flutter/material.dart';
import 'package:movie_database/api/api_service.dart';
import 'package:movie_database/composants/afficherFilm.dart';
import 'package:movie_database/composants/favoritButton.dart';
import 'package:movie_database/services/favorisFilmService.dart';
import 'package:movie_database/objet/film.dart';
import 'package:movie_database/services/propositons.dart';

class RechercheFilm extends StatefulWidget {
  const RechercheFilm({super.key});

  @override
  State<RechercheFilm> createState() => _RechercheFilmState();
}

class _RechercheFilmState extends State<RechercheFilm> {
  String searchQuery = '';
  final FavorisFilmService favorisFilmsService = FavorisFilmService();
  final PropositonsService propositonsService = PropositonsService();
  Future<List<Film>>? films;
  Set<int> favorisIds = {};
  @override
  void initState() {
    super.initState();
    _chargerFavoris();
  }

  // Charger les favoris depuis le service au démarrage
  void _chargerFavoris() async {
    final favoris = await favorisFilmsService.obtenirFavoris();
    setState(() {
      favorisIds = favoris.toSet();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recherche')),
      body: Center(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Entrez un film',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (query) {
                  setState(() {
                    searchQuery = query;
                    films = fetchFilms(searchQuery);
                  });
                },
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Film>>(
                future: films,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    List<Film> filmsList = snapshot.data!;
                    return ListView.builder(
                      itemCount: filmsList.length,
                      itemBuilder: (context, index) {
                        Film film = filmsList[index];
                        return ListTile(
                          leading: film.poster != ''
                              ? Image.network(film.poster)
                              : Image.asset('images/posterdefaut.jpg'),
                          title: Text(film.titre),
                          subtitle: Text(film.dateSortie != 'Date inconnue'
                              ? 'Sortie: ${film.dateSortie}'
                              : 'Date de sortie non disponible'),
                          trailing: FavoriteButton(
                            id: film.id,
                            isFavoritedNotifier:
                                ValueNotifier(favorisIds.contains(film.id)),
                            onToggle: (isFavorited) async {
                              List<String> genres =
                                  await fetchGenres(film.id, 'movie');
                              if (isFavorited) {
                                await favorisFilmsService
                                    .ajouterFavori(film.id);
                                await propositonsService
                                    .addOrUpdatePreferredGenres(genres);
                                favorisIds.add(film.id);
                              } else {
                                await favorisFilmsService
                                    .retirerFavori(film.id);
                                await propositonsService
                                    .removePreferredGenres(genres);
                                favorisIds.remove(film.id);
                              }
                            },
                          ),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => FilmDetailsDialog(film: film),
                            );
                          },
                        );
                      },
                    );
                  } else {
                    return const Center(child: Text('Aucun résultat trouvé'));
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
