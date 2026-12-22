import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'providers/auth_provider.dart';
import 'views/auth/login_screen.dart';
import 'views/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Après `flutterfire configure`, utiliser :
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Firebase.initializeApp();
  await initializeDateFormatting('fr_FR');
  runApp(const ProviderScope(child: FlutterBookingApp()));
}

class FlutterBookingApp extends ConsumerWidget {
  const FlutterBookingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fbUser = ref.watch(firebaseUserProvider);
    return MaterialApp(
      title: 'FlutterBooking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: fbUser.when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('Erreur : $e'))),
        data: (user) => user == null ? const LoginScreen() : const HomeScreen(),
      ),
    );
  }
}