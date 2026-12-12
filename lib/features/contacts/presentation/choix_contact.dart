import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/contacts_provider.dart';
import '../domain/contacts.dart';

/// Sélecteur de contact (V16) : acheteur d'une vente ou fournisseur
/// d'un article, parmi le carnet. « Aucun » = pas de liaison. Si le
/// carnet ne contient aucun contact du type, le champ l'explique et
/// reste sur « Aucun » (création depuis l'écran Contacts).
class ChoixContact extends ConsumerWidget {
  const ChoixContact({
    super.key,
    required this.type,
    required this.valeur,
    required this.onSelected,
    this.label,
  });

  final TypeContact type;

  /// Id du contact choisi, null = aucun.
  final String? valeur;
  final ValueChanged<String?> onSelected;
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = contactsParType(ref.watch(contactsProvider), type);
    final valeurValide = contacts.any((c) => c.id == valeur) ? valeur : null;
    final libelle =
        label ?? (type == TypeContact.acheteur ? 'Acheteur' : 'Fournisseur');
    return DropdownButtonFormField<String?>(
      initialValue: valeurValide,
      decoration: InputDecoration(
        labelText: libelle,
        helperText: contacts.isEmpty
            ? 'Aucun ${type.libelle.toLowerCase()} dans le carnet : '
                  'ajoutez-en un depuis Contacts.'
            : null,
      ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(
            type == TypeContact.acheteur
                ? 'Aucun acheteur lié'
                : 'Aucun fournisseur lié',
          ),
        ),
        for (final contact in contacts)
          DropdownMenuItem<String?>(
            value: contact.id,
            child: Text(contact.nom),
          ),
      ],
      onChanged: onSelected,
    );
  }
}
