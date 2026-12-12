import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

/// Instance unique de la base locale, fermée avec le conteneur.
final baseDeDonneesProvider = Provider<BaseDeDonnees>((ref) {
  final base = BaseDeDonnees();
  ref.onDispose(base.close);
  return base;
});
