import 'package:flutter/material.dart';
import 'package:movie_database/objet/serie.dart';
import 'package:movie_database/composants/detailesSeries.dart';

class SerieDetailsDialog extends StatelessWidget {
  final Serie serie;

  const SerieDetailsDialog({super.key, required this.serie});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(serie.titre),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (serie.poster.isNotEmpty)
            Image.network(
              serie.poster,
              height: 200,
              fit: BoxFit.cover,
            ),
          const SizedBox(height: 10),
          Text('Date de Sortie: ${serie.dateSortie}'),
          const SizedBox(height: 10),
          Text(
            serie.description,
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
                builder: (context) => DetailSeriePage(serie: serie),
              ),
            );
          },
          child: const Text('Voir plus de détails'),
        ),
      ],
    );
  }
}
