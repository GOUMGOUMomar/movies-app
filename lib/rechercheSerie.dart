import 'package:flutter/material.dart';
import 'dart:async';
import 'package:movie_database/api/api_service.dart';
import 'package:movie_database/composants/afficherSerie.dart';
import 'package:movie_database/composants/favoritButton.dart';
import 'package:movie_database/objet/serie.dart';
import 'package:movie_database/services/favorisSerieService.dart';
import 'package:movie_database/services/propositons.dart';

class RechercheSerie extends StatefulWidget {
  const RechercheSerie({super.key});

  @override
  State<RechercheSerie> createState() => _RechercheSerieState();
}

class _RechercheSerieState extends State<RechercheSerie> {
  String searchQuery = '';
  Future<List<Serie>>? series;
  final FavorisSeriesService favorisSeriesService = FavorisSeriesService();
  final PropositonsService propositonsService = PropositonsService();
  Set<int> favorisIds = {};

  @override
  void initState() {
    super.initState();
    _chargerFavoris();
  }

  // Charger les favoris depuis le service au démarrage
  void _chargerFavoris() async {
    final favoris = await favorisSeriesService.obtenirFavorisSeries();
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
                  labelText: 'Entrez une série',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (query) {
                  setState(() {
                    searchQuery = query;
                    series = fetchSeries(searchQuery);
                  });
                },
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Serie>>(
                future: series,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    List<Serie> seriesList = snapshot.data!;
                    return ListView.builder(
                      itemCount: seriesList.length,
                      itemBuilder: (context, index) {
                        Serie serie = seriesList[index];
                        return ListTile(
                          leading: serie.poster != ''
                              ? Image.network(serie.poster)
                              : Image.asset('images/posterdefaut.jpg'),
                          title: Text(serie.titre),
                          subtitle: Text(serie.dateSortie != 'Date inconnue'
                              ? 'Sortie: ${serie.dateSortie}'
                              : 'Date de sortie non disponible'),
                          trailing: FavoriteButton(
                            id: serie.id,
                            isFavoritedNotifier:
                                ValueNotifier(favorisIds.contains(serie.id)),
                            onToggle: (isFavorited) async {
                              List<String> genres =
                                  await fetchGenres(serie.id, 'tv');
                              if (isFavorited) {
                                await favorisSeriesService
                                    .ajouterSerieFavori(serie.id);
                                await propositonsService
                                    .addOrUpdatePreferredGenres(genres);
                                favorisIds.add(serie.id);
                              } else {
                                await favorisSeriesService
                                    .retirerSerieFavori(serie.id);
                                await propositonsService
                                    .removePreferredGenres(genres);
                                favorisIds.remove(serie.id);
                              }
                            },
                          ),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => SerieDetailsDialog(serie: serie),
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
