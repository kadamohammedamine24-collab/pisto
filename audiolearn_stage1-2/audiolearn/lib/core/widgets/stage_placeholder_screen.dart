import 'package:flutter/material.dart';

import 'state_widgets.dart';

/// Écran d'attente pour les fonctionnalités des étapes suivantes.
class StagePlaceholderScreen extends StatelessWidget {
  const StagePlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.stage,
    this.standalone = false,
  });

  final String title;
  final IconData icon;
  final int stage;
  final bool standalone;

  @override
  Widget build(BuildContext context) {
    final body = EmptyState(
      icon: icon,
      title: title,
      message: 'Cet écran sera implémenté à l’étape $stage du projet.',
    );
    if (!standalone) return body;
    return Scaffold(appBar: AppBar(title: Text(title)), body: body);
  }
}
