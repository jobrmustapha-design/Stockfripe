import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

/// Point d'entrée de StockFripe.
void main() {
  runApp(const ProviderScope(child: StockFripeApp()));
}
