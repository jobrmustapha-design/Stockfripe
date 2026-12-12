// Sauvegarde protégée (étape 17, V8) : sauvegarde automatique locale
// datée (même JSON que la sauvegarde V3) conservée sur l'appareil,
// régénérée au plus une fois par jour, et rappel doux d'export
// manuel. Décisions en logique pure testée, aucun accès stockage ici.

// Clé SharedPreferences du JSON de la sauvegarde automatique.
const cleSauvegardeAutoJson = 'sauvegarde_auto_json_v1';

/// Clé de la date (ISO) de la dernière sauvegarde automatique.
const cleSauvegardeAutoDate = 'sauvegarde_auto_date_v1';

/// Clé de la date (ISO) du dernier export manuel.
const cleDernierExportManuel = 'sauvegarde_dernier_export_v1';

/// Clé de la date (ISO) du dernier masquage du rappel d'export.
const cleRappelExportMasque = 'sauvegarde_rappel_masque_v1';

/// Délai avant rappel d'export manuel.
const delaiRappelExport = Duration(days: 7);

bool _memeJour(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Faut-il régénérer la sauvegarde automatique ?
///
/// Oui si des données existent et qu'aucune sauvegarde auto n'a été
/// faite aujourd'hui (jamais faite, ou faite un jour précédent).
/// Jamais sans données : ne pas écraser une sauvegarde utile par un
/// état vide (ex. après effacement volontaire, les clés sont de
/// toute façon supprimées).
bool doitRegenererSauvegardeAuto({
  required DateTime? derniereAuto,
  required DateTime maintenant,
  required bool aDesDonnees,
}) {
  if (!aDesDonnees) return false;
  if (derniereAuto == null) return true;
  return !_memeJour(derniereAuto, maintenant);
}

/// Faut-il rappeler d'exporter une sauvegarde hors de l'appareil ?
///
/// Oui si des données existent et que le dernier export manuel date
/// de plus de 7 jours (ou n'a jamais eu lieu), sauf si le rappel a
/// été masqué il y a 7 jours ou moins (il reviendra ensuite).
bool doitRappelerExport({
  required DateTime? dernierExportManuel,
  required DateTime maintenant,
  required bool aDesDonnees,
  DateTime? rappelMasqueLe,
}) {
  if (!aDesDonnees) return false;
  if (rappelMasqueLe != null &&
      maintenant.difference(rappelMasqueLe) <= delaiRappelExport) {
    return false;
  }
  if (dernierExportManuel == null) return true;
  return maintenant.difference(dernierExportManuel) > delaiRappelExport;
}

/// Date ISO relue tolérante (null si absente ou illisible).
DateTime? lireDateSauvegarde(String? brut) =>
    brut == null ? null : DateTime.tryParse(brut);

/// Libellé relatif d'une date de sauvegarde : « aujourd'hui »,
/// « hier », « il y a X jours », « jamais ».
String libelleDateSauvegarde(DateTime? date, DateTime maintenant) {
  if (date == null) return 'jamais';
  final jours = DateTime(
    maintenant.year,
    maintenant.month,
    maintenant.day,
  ).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (jours <= 0) return "aujourd'hui";
  if (jours == 1) return 'hier';
  return 'il y a $jours jours';
}
