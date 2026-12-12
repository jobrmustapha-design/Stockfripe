/// Stockage des photos d'articles, adapté à la plateforme :
/// fichier local sur mobile/desktop, data URL base64 sur le web.
/// Aucun `dart:io` n'est importé sur le web (imports conditionnels).
export 'photo_stockage_stub.dart'
    if (dart.library.io) 'photo_stockage_io.dart'
    if (dart.library.js_interop) 'photo_stockage_web.dart';
