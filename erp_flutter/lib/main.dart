import 'package:erp_flutter/app.dart';
import 'package:erp_flutter/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi locale Bahasa Indonesia untuk DateFormat (nama bulan, hari, dll).
  await initializeDateFormatting('id_ID');

  var isFirebaseReady = false;
  if (DefaultFirebaseOptions.isConfigured) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    isFirebaseReady = true;
  }

  runApp(ErpApp(isFirebaseReady: isFirebaseReady));
}
