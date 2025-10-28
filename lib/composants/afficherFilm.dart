import 'package:flutter/material.dart';
import 'package:movie_database/composants/detailesFilm.dart';
import 'package:movie_database/objet/film.dart';

class FilmDetailsDialog extends StatelessWidget {
  final Film film;

  const FilmDetailsDialog({super.key, required this.film});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(film.titre),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (film.poster.isNotEmpty)
            Image.network(
              film.poster,
              height: 200,
              fit: BoxFit.cover,
            ),
          const SizedBox(height: 10),
          Text('Date de Sortie: ${film.dateSortie}'),
          const SizedBox(height: 10),
          Text(
            film.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailFilmPage(film: film),
              ),
            );
          },
          child: const Text('Voir plus de détails'),
        ),
      ],
    );
  }
}
