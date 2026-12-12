import '../domain/notification_locale.dart';

/// Abstraction des notifications système (étape 13, V4).
///
/// État actuel : centre in-app complet (cloche, réglages, déduplication,
/// lues persistées). Les notifications système du téléphone
/// (flutter_local_notifications + timezone, permissions Android 13+ /
/// iOS, repli web) se brancheront ici sans toucher au domaine ni à
/// l'interface : implémenter cette classe, demander la permission en
/// contexte (bouton « Activer » de l'écran Notifications), puis
/// planifier/afficher les [NotificationLocale] générées.
abstract class ServiceNotificationsSysteme {
  /// Demande la permission système. Retourne vrai si accordée.
  Future<bool> demanderPermission();

  /// Affiche une notification système immédiate.
  Future<void> afficher(NotificationLocale notification);
}

/// Implémentation actuelle : aucune notification système, tout reste
/// dans le centre in-app (aucune donnée ne quitte l'appareil).
class NotificationsSystemeInactives implements ServiceNotificationsSysteme {
  const NotificationsSystemeInactives();

  @override
  Future<bool> demanderPermission() async => false;

  @override
  Future<void> afficher(NotificationLocale notification) async {}
}
