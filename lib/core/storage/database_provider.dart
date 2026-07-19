import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'isar_database.dart';
import '../../features/vault/models/vault_models.dart';

final databaseProvider = Provider((ref) {
  return IsarDatabase();
});

final databaseInitProvider = FutureProvider((ref) async {
  final db = ref.read(databaseProvider);
  await db.init();
});

// Listens to database changes and provides a real-time list of VaultItems
final vaultItemsProvider = StreamProvider<List<VaultItem>>((ref) {
  final db = ref.read(databaseProvider);

  // Using the auto-generated getter directly avoids the bracket parsing error
  return db.isar.vaultItems
      .where()
      .sortByCreatedAtDesc()
      .watch(fireImmediately: true);
});
