import 'package:flutter/material.dart';

import 'app/rangoli_app.dart';

Future<void> main() async {
  // Ensures Flutter engine/services are initialized
  // before we initialize storage, audio, ads, etc. later.
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const RangoliApp());
}