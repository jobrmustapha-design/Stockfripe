import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../stock/application/stock_providers.dart';
import 'abonnement_providers.dart';

/// Ouvre le formulaire d'ajout d'article si le plafond gratuit le permet,
/// sinon le paywall.
///
/// [cible] est le chemin du formulaire avec ses éventuels paramètres de
/// préremplissage (ex. `/stock/nouveau?prixAchat=12`).
void allerAjouterArticle(
  BuildContext context,
  WidgetRef ref, {
  String cible = '/stock/nouveau',
}) {
  final premium = ref.read(premiumProvider).value ?? false;
  final actifs = ref.read(nombreArticlesActifsProvider);
  if (peutAjouterArticle(premium, actifs)) {
    context.go(cible);
  } else {
    context.go('/abonnement');
  }
}
