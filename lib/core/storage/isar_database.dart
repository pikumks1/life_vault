import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

// Nayi file ka absolute import
import 'package:life_vault/features/vault/models/vault_models.dart';

class IsarDatabase {
  late Isar isar;

  Future init() async {
    final dir = await getApplicationDocumentsDirectory();

    isar = await Isar.open(
      [DocCategorySchema, VaultItemSchema],
      directory: dir.path,
    );
  }
}
