/// Mode brocante (étape 11) : session d'achat sur le terrain
/// (vide-grenier, brocante, boutique) avec budget et saisie rapide.
/// Logique pure testée ; la session est persistée localement pour
/// survivre à un redémarrage de l'app.
library;

/// Un achat saisi pendant la session (déjà ajouté au stock).
class AchatBrocante {
  const AchatBrocante({
    required this.nom,
    required this.categorie,
    required this.prixAchat,
    required this.prixVenteEstime,
  });

  final String nom;
  final String categorie;
  final double prixAchat;

  /// Prix de revente estimé sur place (0 = pas d'estimation).
  final double prixVenteEstime;

  /// Marge potentielle de l'achat (estimé − achat), 0 sans estimation.
  double get margePotentielle =>
      prixVenteEstime > 0 ? prixVenteEstime - prixAchat : 0;

  Map<String, Object?> versJson() => {
        'nom': nom,
        'categorie': categorie,
        'prixAchat': prixAchat,
        'prixVenteEstime': prixVenteEstime,
      };

  static AchatBrocante depuisJson(Map<String, dynamic> json) =>
      AchatBrocante(
        nom: json['nom'] as String? ?? '',
        categorie: json['categorie'] as String? ?? 'Divers',
        prixAchat: (json['prixAchat'] as num?)?.toDouble() ?? 0,
        prixVenteEstime:
            (json['prixVenteEstime'] as num?)?.toDouble() ?? 0,
      );
}

/// Session brocante en cours : budget, lieu et achats.
class SessionBrocante {
  const SessionBrocante({
    required this.budget,
    required this.lieu,
    required this.debut,
    required this.achats,
  });

  /// Budget de la sortie en euros (0 = sans budget).
  final double budget;
  final String lieu;
  final DateTime debut;
  final List<AchatBrocante> achats;

  int get nombreArticles => achats.length;

  /// Total dépensé pendant la session.
  double get depense => achats.fold<double>(0, (s, a) => s + a.prixAchat);

  /// Budget restant (négatif si dépassé), null sans budget.
  double? get budgetRestant => budget > 0 ? budget - depense : null;

  /// Le budget est-il dépassé ?
  bool get budgetDepasse => budget > 0 && depense > budget;

  /// Marge potentielle totale des achats estimés.
  double get margePotentielleTotale =>
      achats.fold<double>(0, (s, a) => s + a.margePotentielle);

  /// Marge potentielle en % de la dépense (null si rien dépensé).
  double? get margePotentiellePourcent =>
      depense > 0 ? margePotentielleTotale / depense * 100 : null;

  SessionBrocante avecAchat(AchatBrocante achat) => SessionBrocante(
        budget: budget,
        lieu: lieu,
        debut: debut,
        achats: [...achats, achat],
      );

  Map<String, Object?> versJson() => {
        'budget': budget,
        'lieu': lieu,
        'debut': debut.toIso8601String(),
        'achats': [for (final a in achats) a.versJson()],
      };

  static SessionBrocante? depuisJson(Map<String, dynamic> json) {
    final debut = DateTime.tryParse(json['debut'] as String? ?? '');
    if (debut == null) return null;
    return SessionBrocante(
      budget: (json['budget'] as num?)?.toDouble() ?? 0,
      lieu: json['lieu'] as String? ?? '',
      debut: debut,
      achats: [
        for (final a in (json['achats'] as List<dynamic>? ?? const []))
          if (a is Map<String, dynamic>) AchatBrocante.depuisJson(a),
      ],
    );
  }
}
