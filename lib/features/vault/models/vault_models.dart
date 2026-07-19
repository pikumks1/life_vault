import 'package:isar/isar.dart';

part 'vault_models.g.dart';

@collection
class DocCategory {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String name;

  bool isDefault = false;
}

@collection
class VaultItem {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String title;

  late String filePath;

  @Index(type: IndexType.value)
  String? ocrText;

  List<String> tags = [];

  // FAST NOSQL APPROACH: Seedha category ka naam save karenge
  @Index(type: IndexType.value)
  late String categoryName;

  DateTime? expiryDate;
  DateTime? reminderDate;
  String? notes;

  bool isFavorite = false;
  bool isTrashed = false;
  DateTime? trashedAt;

  @Index()
  DateTime createdAt = DateTime.now();
}
