import 'package:drift/native.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/core/data/providers.dart';

/// Base Drift en mémoire pour les tests (rien ne touche le disque).
BaseDeDonnees baseEnMemoire() =>
    BaseDeDonnees.pourTests(NativeDatabase.memory());

/// Surcharges de providers pour les tests : base en mémoire.
// ignore: strict_top_level_inference (le type Override n'est pas exporté)
surchargesTest(BaseDeDonnees base) => [
      baseDeDonneesProvider.overrideWithValue(base),
    ];
