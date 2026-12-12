import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/depenses_boutique.dart';

/// Mapping dépense -> boutique (étape 26, V16), persisté en
/// SharedPreferences. Sans stockage (tests) : en mémoire seulement.
class DepensesBoutiqueNotifier extends Notifier<DepensesBoutique> {
  @override
  DepensesBoutique build() {
    try {
      return decoderDepensesBoutique(
        ref.read(sharedPrefsProvider).getString(cleDepensesBoutique),
      );
    } catch (_) {
      return const {};
    }
  }

  /// Rattache (ou détache si [boutiqueId] null) une dépense.
  Future<void> rattacher(int depenseId, String? boutiqueId) async {
    final nouveau = rattacherDepense(
      state,
      depenseId: depenseId,
      boutiqueId: boutiqueId,
    );
    if (identical(nouveau, state)) return;
    state = nouveau;
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleDepensesBoutique, encoderDepensesBoutique(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }
}

final depensesBoutiqueProvider =
    NotifierProvider<DepensesBoutiqueNotifier, DepensesBoutique>(
      DepensesBoutiqueNotifier.new,
    );
