import 'package:flutter/material.dart';

class FavoriteButton extends StatelessWidget {
  final int id;
  final ValueNotifier<bool> isFavoritedNotifier;
  final Future<void> Function(bool isFavorited) onToggle;

  const FavoriteButton({
    Key? key,
    required this.id,
    required this.isFavoritedNotifier,
    required this.onToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isFavoritedNotifier,
      builder: (context, isFavorited, child) {
        return IconButton(
          icon: Icon(
            isFavorited ? Icons.favorite : Icons.favorite_border,
            color: isFavorited ? Colors.red : null,
          ),
          onPressed: () async {
            final newStatus = !isFavorited;
            isFavoritedNotifier.value = newStatus;
            await onToggle(newStatus);
          },
        );
      },
    );
  }
}
