import '../../../core/data/database.dart';
import 'trophees.dart';

/// Récap hebdomadaire partageable (étape 28, V18) : les 7 derniers
/// jours en texte prêt à partager, enrichi des trophées débloqués.
/// Généré localement, agrégats seulement. Logique pure testée.

String _euros(double v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} €';

/// Texte du récap des 7 derniers jours (jour courant inclus).
String texteRecapHebdo({
  required List<VenteAvecArticle> ventes,
  required List<Trophee> trophees,
  required DateTime maintenant,
  String nomBoutique = '',
}) {
  final jour = DateTime(maintenant.year, maintenant.month, maintenant.day);
  final debut = jour.subtract(const Duration(days: 6));
  final recentes = ventes.where((v) {
    final d = DateTime(
      v.vente.dateVente.year,
      v.vente.dateVente.month,
      v.vente.dateVente.day,
    );
    return !d.isBefore(debut) && !d.isAfter(jour);
  }).toList();
  final ca = recentes.fold<double>(0, (t, v) => t + v.vente.prixReel);
  final benefice = recentes.fold<double>(0, (t, v) => t + v.margeReelle);
  final debloques = tropheesDebloques(trophees);

  final lignes = <String>[
    'StockFripe — ma semaine'
        '${nomBoutique.trim().isEmpty ? '' : ' · ${nomBoutique.trim()}'}',
    'Ventes (7 derniers jours) : ${recentes.length}',
    'Chiffre d’affaires : ${_euros(ca)}',
    'Bénéfice : ${_euros(benefice)}',
    if (debloques.isEmpty)
      'Trophées : aucun pour le moment, ça vient !'
    else ...[
      'Trophées débloqués : ${debloques.length} / ${trophees.length}',
      for (final t in debloques) '🏆 ${t.titre}',
    ],
  ];
  return lignes.join('\n');
}
