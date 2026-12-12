import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';

/// Dépenses annexes observées en direct depuis la base locale
/// (étape 19, V9), plus récentes d'abord.
final depensesProvider = StreamProvider<List<Depense>>((ref) {
  return ref.watch(baseDeDonneesProvider).observerDepenses();
});
