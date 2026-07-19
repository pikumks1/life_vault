import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/storage/isar_database.dart';
import 'core/storage/database_provider.dart';
import 'features/vault/views/home_screen.dart';

void main() async {
  // Flutter engine ko ready hone do
  WidgetsFlutterBinding.ensureInitialized();

  // App start hote hi pehle database setup karenge
  final db = IsarDatabase();
  await db.init();

  runApp(
    // ProviderScope Riverpod ko poori app me enable karta hai
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
      ],
      child: const LifeVaultApp(),
    ),
  );
}

class LifeVaultApp extends StatelessWidget {
  const LifeVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life Vault',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
