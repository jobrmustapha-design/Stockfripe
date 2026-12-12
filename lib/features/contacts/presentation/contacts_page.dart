import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../compte/application/compte_providers.dart' show initialesBoutique;
import '../../reglages/domain/export_csv.dart';
import '../../stock/application/stock_providers.dart';
import '../application/contacts_provider.dart';
import '../domain/contacts.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Contacts » (étape 26, V16) : carnet local d'acheteurs et
/// de fournisseurs, recherche, stats par contact alimentées par les
/// liaisons (vente → acheteur, article → fournisseur). 100 % local.
class ContactsPage extends ConsumerStatefulWidget {
  const ContactsPage({super.key});

  @override
  ConsumerState<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends ConsumerState<ContactsPage> {
  String _recherche = '';
  TypeContact? _filtreType;

  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(contactsProvider);
    final articles = ref.watch(tousArticlesProvider).value ?? const [];
    final ventes = ref.watch(ventesProvider).value ?? const [];
    final stats = {
      for (final s in statsParContact(
        contacts: contacts,
        articles: articles,
        ventes: ventes,
        liaisonsAcheteur: ref.watch(liaisonsAcheteurProvider),
        liaisonsFournisseur: ref.watch(liaisonsFournisseurProvider),
      ))
        s.contact.id: s,
    };
    final visibles = rechercherContacts(
      contacts,
      _recherche,
      type: _filtreType,
    );
    final acheteurs = contactsParType(contacts, TypeContact.acheteur).length;
    final fournisseurs = contacts.length - acheteurs;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/reglages'),
        ),
        title: const TitreMarque('Contacts'),
        actions: [
          IconButton(
            key: const Key('contacts_export_csv'),
            tooltip: 'Exporter les contacts (CSV)',
            icon: const Icon(Icons.ios_share_outlined),
            onPressed: contacts.isEmpty
                ? null
                : () => _exporterCsv(context, contacts),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('bouton_ajouter_contact'),
        onPressed: () => _ouvrirFormulaire(context),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Contact'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            CarteHero(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clients & fournisseurs',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTokens.creme.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTokens.espaceXs),
                  Text(
                    '${contacts.length} contact(s)',
                    key: const Key('contacts_total'),
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(color: AppTokens.limeAccent),
                  ),
                  const SizedBox(height: AppTokens.espaceXs),
                  Text(
                    '$acheteurs acheteur(s) · $fournisseurs '
                    'fournisseur(s). Liez une vente à son acheteur '
                    'depuis le reçu, un article à son fournisseur '
                    'depuis son formulaire : les statistiques suivent.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTokens.creme.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('champ_recherche_contacts'),
              decoration: const InputDecoration(
                hintText: 'Rechercher un contact, une note…',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _recherche = v),
            ),
            const SizedBox(height: AppTokens.espaceS),
            Wrap(
              spacing: AppTokens.espaceS,
              runSpacing: AppTokens.espaceS,
              children: [
                FilterChip(
                  key: const Key('filtre_contact_tous'),
                  label: const Text('Tous'),
                  selected: _filtreType == null,
                  onSelected: (_) => setState(() => _filtreType = null),
                ),
                for (final type in TypeContact.values)
                  FilterChip(
                    key: Key('filtre_contact_${type.code}'),
                    label: Text('${type.libelle}s'),
                    selected: _filtreType == type,
                    onSelected: (_) => setState(
                      () => _filtreType = _filtreType == type ? null : type,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            if (contacts.isEmpty)
              EtatVideIllustre(
                icone: Icons.contacts_outlined,
                titre: 'Aucun contact pour le moment',
                message:
                    'Vos acheteurs réguliers et vos fournisseurs '
                    '(brocantes, grossistes, vide-greniers) : '
                    'notez-les ici pour suivre qui vous rapporte '
                    'le plus et où part votre capital.',
                actionLibelle: 'Ajouter un contact',
                onAction: () => _ouvrirFormulaire(context),
              )
            else if (visibles.isEmpty)
              const EtatVideIllustre(
                icone: Icons.search_off_outlined,
                titre: 'Aucun contact trouvé',
                message: 'Essayez un autre nom ou réinitialisez le filtre.',
              )
            else
              for (final contact in visibles)
                Card(
                  key: Key('contact_${contact.id}'),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(initialesBoutique(contact.nom)),
                    ),
                    title: Text(contact.nom),
                    subtitle: Text(_sousTitre(contact, stats[contact.id])),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Chip(
                          label: Text(contact.type.libelle),
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          key: Key('contact_supprimer_${contact.id}'),
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Supprimer',
                          onPressed: () =>
                              _confirmerSuppression(context, contact),
                        ),
                      ],
                    ),
                    onTap: () => _ouvrirFormulaire(context, contact: contact),
                  ),
                ),
            const SizedBox(height: 88),
          ],
        ),
      ),
    );
  }

  String _sousTitre(Contact contact, StatsContact? stats) {
    final morceaux = <String>[
      if (contact.coordonnees.trim().isNotEmpty) contact.coordonnees.trim(),
      if (contact.note.trim().isNotEmpty) contact.note.trim(),
    ];
    if (stats != null) {
      if (contact.type == TypeContact.acheteur) {
        morceaux.add(
          stats.ventes == 0
              ? 'Aucune vente liée'
              : '${stats.ventes} vente(s) · '
                    'CA ${_formatEuros.format(stats.chiffreAffaires)} · '
                    'bénéfice ${_formatEuros.format(stats.benefice)}',
        );
      } else {
        morceaux.add(
          stats.articlesAchetes == 0
              ? 'Aucun article lié'
              : '${stats.articlesAchetes} article(s) · '
                    'capital ${_formatEuros.format(stats.capital)} · '
                    '${stats.enStock} en stock',
        );
      }
    }
    return morceaux.join(' · ');
  }

  /// Export CSV du carnet (V18) : partage fichier, repli copie.
  Future<void> _exporterCsv(
    BuildContext context,
    List<Contact> contacts,
  ) async {
    final contenu = genererCsvContacts(contacts);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(contenu),
              name: 'contacts_stockfripe.csv',
              mimeType: 'text/csv',
            ),
          ],
          subject: 'Export des contacts StockFripe',
        ),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: contenu));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contacts copiés (CSV) dans le presse-papiers.'),
          ),
        );
      }
    }
  }

  Future<void> _confirmerSuppression(
    BuildContext context,
    Contact contact,
  ) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce contact ?'),
        content: Text(
          '« ${contact.nom} » sera supprimé du carnet. Ses ventes et '
          'articles liés restent, simplement sans contact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('contact_confirmer_suppression'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme ?? false) {
      await ref.read(contactsProvider.notifier).supprimer(contact.id);
    }
  }

  Future<void> _ouvrirFormulaire(
    BuildContext context, {
    Contact? contact,
  }) async {
    final enregistre = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _FormulaireContact(contact: contact),
    );
    if ((enregistre ?? false) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            contact == null ? 'Contact ajouté.' : 'Contact modifié.',
          ),
        ),
      );
    }
  }
}

/// Formulaire d'ajout / modification d'un contact (feuille modale).
class _FormulaireContact extends ConsumerStatefulWidget {
  const _FormulaireContact({this.contact});

  final Contact? contact;

  @override
  ConsumerState<_FormulaireContact> createState() => _FormulaireContactState();
}

class _FormulaireContactState extends ConsumerState<_FormulaireContact> {
  late final TextEditingController _nom;
  late final TextEditingController _coordonnees;
  late final TextEditingController _note;
  late TypeContact _type;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    final c = widget.contact;
    _nom = TextEditingController(text: c?.nom ?? '');
    _coordonnees = TextEditingController(text: c?.coordonnees ?? '');
    _note = TextEditingController(text: c?.note ?? '');
    _type = c?.type ?? TypeContact.acheteur;
  }

  @override
  void dispose() {
    _nom.dispose();
    _coordonnees.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final erreur = validerContact(_nom.text);
    if (erreur != null) {
      setState(() => _erreur = erreur);
      return;
    }
    final notifier = ref.read(contactsProvider.notifier);
    final existant = widget.contact;
    if (existant == null) {
      await notifier.ajouter(
        nom: _nom.text,
        type: _type,
        note: _note.text,
        coordonnees: _coordonnees.text,
      );
    } else {
      await notifier.modifier(
        existant.id,
        nom: _nom.text,
        type: _type,
        note: _note.text,
        coordonnees: _coordonnees.text,
      );
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: AppTokens.espaceM,
        right: AppTokens.espaceM,
        top: AppTokens.espaceM,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppTokens.espaceM,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.contact == null
                  ? 'Nouveau contact'
                  : 'Modifier le contact',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppTokens.espaceM),
            SegmentedButton<TypeContact>(
              key: const Key('contact_type'),
              segments: [
                for (final type in TypeContact.values)
                  ButtonSegment(value: type, label: Text(type.libelle)),
              ],
              selected: {_type},
              onSelectionChanged: (choix) =>
                  setState(() => _type = choix.first),
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('champ_contact_nom'),
              controller: _nom,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nom',
                hintText: 'Ex. Marie D. ou Brocante de Lille',
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('champ_contact_coordonnees'),
              controller: _coordonnees,
              decoration: const InputDecoration(
                labelText: 'Coordonnées (optionnel)',
                hintText: 'Pseudo, téléphone, e-mail…',
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('champ_contact_note'),
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (optionnel)',
                hintText: 'Ex. Achète surtout du vintage, paie vite',
              ),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: AppTokens.espaceS),
              Text(
                _erreur!,
                key: const Key('contact_erreur'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTokens.rougeErreur,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppTokens.espaceL),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceM),
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('contact_enregistrer'),
                    onPressed: _enregistrer,
                    icon: const Icon(Icons.check),
                    label: const Text('Enregistrer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
