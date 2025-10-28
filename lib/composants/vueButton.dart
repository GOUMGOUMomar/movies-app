import 'package:flutter/material.dart';

class ViewedButton extends StatelessWidget {
  final int episodeId;
  final ValueNotifier<bool> isSeenNotifier;
  final Future<void> Function(bool isSeen) onToggle;

  const ViewedButton({
    super.key,
    required this.episodeId,
    required this.isSeenNotifier,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isSeenNotifier,
      builder: (context, isSeen, child) {
        return IconButton(
          icon: Icon(
            isSeen ? Icons.check_circle : Icons.check_circle_outline,
            color: isSeen ? Colors.green : Colors.grey,
          ),
          onPressed: () async {
            final newStatus = !isSeen;
            isSeenNotifier.value = newStatus; 
            await onToggle(newStatus); 
          },
        );
      },
    );
  }
}
