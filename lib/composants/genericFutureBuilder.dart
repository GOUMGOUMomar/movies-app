import 'package:flutter/material.dart';

class GenericFutureBuilder<T> extends StatelessWidget {
  final Future<List<T>>? future;
  final Widget Function(T item) itemBuilder;
  final String emptyMessage;
  final String errorMessage;

  const GenericFutureBuilder({
    super.key,
    required this.future,
    required this.itemBuilder,
    this.emptyMessage = 'Aucun élément trouvé.',
    this.errorMessage = 'Erreur lors du chargement des données.',
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('$errorMessage\n${snapshot.error}'));
        } else if (snapshot.hasData && snapshot.data!.isEmpty) {
          return Center(child: Text(emptyMessage));
        } else if (snapshot.hasData) {
          final items = snapshot.data!;
          return Column(
            children: items.map((item) => itemBuilder(item)).toList(),
          );
        } else {
          return Center(child: Text(emptyMessage));
        }
      },
    );
  }
}
