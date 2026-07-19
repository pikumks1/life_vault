import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/vault_models.dart';
import '../../../core/storage/database_provider.dart';
import '../../../core/utils/app_alerts.dart';

// Changed to ConsumerWidget to allow database access
class DocumentDetailScreen extends ConsumerWidget {
  final VaultItem document;

  const DocumentDetailScreen({super.key, required this.document});

  void _showRenameDialog(BuildContext context, WidgetRef ref) {
    final TextEditingController nameController =
        TextEditingController(text: document.title);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Document'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'New Title (e.g. Updated Aadhaar)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;

              final db = ref.read(databaseProvider);
              document.title = nameController.text.trim();

              // Update the document in Isar
              await db.isar.writeTxn(() async {
                await db.isar.vaultItems.put(document);
              });

              if (!context.mounted) return;
              Navigator.pop(context);
              AppAlerts.showSuccess(context, 'Document renamed successfully.');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document?'),
        content: const Text('This action cannot be undone. Are you sure?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final db = ref.read(databaseProvider);

              // Delete from Isar using the document ID
              await db.isar.writeTxn(() async {
                await db.isar.vaultItems.delete(document.id);
              });

              if (!context.mounted) return;
              Navigator.pop(context); // Close Dialog
              Navigator.pop(context); // Go back to Home Screen
              AppAlerts.showSuccess(context, 'Document deleted.');
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(document.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showRenameDialog(context, ref),
            tooltip: 'Rename Document',
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () => _showDeleteDialog(context, ref),
            tooltip: 'Delete Document',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Category: ${document.categoryName}',
                style: const TextStyle(
                    color: Colors.blueAccent, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),

            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(document.filePath),
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Center(child: Text('Error loading image.')),
              ),
            ),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 10),

            // Display the extracted text from Google ML Kit
            const Text(
              'Extracted Text / Document Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: SelectableText(
                document.ocrText != null && document.ocrText!.isNotEmpty
                    ? document.ocrText!
                    : 'No text was detected in this document.',
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
