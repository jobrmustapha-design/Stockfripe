import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reglages/application/theme_prefs_provider.dart';
import '../domain/contacts.dart';

/// Carnet de contacts (étape 26, V16), persisté en
/// SharedPreferences. Sans stockage (tests) : en mémoire seulement.
class ContactsNotifier extends Notifier<List<Contact>> {
  @override
  List<Contact> build() {
    try {
      return decoderContacts(
        ref.read(sharedPrefsProvider).getString(cleContacts),
      );
    } catch (_) {
      return const [];
    }
  }

  Future<void> _enregistrer(List<Contact> nouveau) async {
    if (identical(nouveau, state)) return;
    state = nouveau;
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cleContacts, encoderContacts(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }

  /// Ajoute un contact et retourne son id (null si nom vide).
  Future<String?> ajouter({
    required String nom,
    required TypeContact type,
    String note = '',
    String coordonnees = '',
  }) async {
    if (validerContact(nom) != null) return null;
    final id = 'contact_${DateTime.now().microsecondsSinceEpoch}';
    await _enregistrer(
      ajouterContact(
        state,
        nouvelId: id,
        nom: nom,
        type: type,
        note: note,
        coordonnees: coordonnees,
      ),
    );
    return id;
  }

  Future<void> modifier(
    String id, {
    String? nom,
    TypeContact? type,
    String? note,
    String? coordonnees,
  }) => _enregistrer(
    modifierContact(
      state,
      id,
      nom: nom,
      type: type,
      note: note,
      coordonnees: coordonnees,
    ),
  );

  Future<void> supprimer(String id) =>
      _enregistrer(supprimerContact(state, id));
}

final contactsProvider = NotifierProvider<ContactsNotifier, List<Contact>>(
  ContactsNotifier.new,
);

/// Base des mappings article -> contact (acheteur / fournisseur),
/// persistés en SharedPreferences sous des clés distinctes.
abstract class LiaisonsContactNotifier extends Notifier<LiaisonsContact> {
  String get cle;

  @override
  LiaisonsContact build() {
    try {
      return decoderLiaisonsContact(
        ref.read(sharedPrefsProvider).getString(cle),
      );
    } catch (_) {
      return const {};
    }
  }

  /// Lie (ou délie si [contactId] null) un article à un contact.
  Future<void> lier(int articleId, String? contactId) async {
    final nouveau = lierContact(
      state,
      articleId: articleId,
      contactId: contactId,
    );
    if (identical(nouveau, state)) return;
    state = nouveau;
    try {
      await ref
          .read(sharedPrefsProvider)
          .setString(cle, encoderLiaisonsContact(state));
    } catch (_) {
      // Pas de stockage (tests) : en mémoire seulement.
    }
  }
}

/// Acheteur lié à chaque vente (articleId -> contactId).
class LiaisonsAcheteurNotifier extends LiaisonsContactNotifier {
  @override
  String get cle => cleVentesAcheteur;
}

final liaisonsAcheteurProvider =
    NotifierProvider<LiaisonsAcheteurNotifier, LiaisonsContact>(
      LiaisonsAcheteurNotifier.new,
    );

/// Fournisseur lié à chaque article (articleId -> contactId).
class LiaisonsFournisseurNotifier extends LiaisonsContactNotifier {
  @override
  String get cle => cleArticlesFournisseur;
}

final liaisonsFournisseurProvider =
    NotifierProvider<LiaisonsFournisseurNotifier, LiaisonsContact>(
      LiaisonsFournisseurNotifier.new,
    );
