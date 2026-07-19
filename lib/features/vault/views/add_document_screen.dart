import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart' as fp;
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:docx_to_text/docx_to_text.dart';
import '../models/vault_models.dart';
import '../../../core/storage/database_provider.dart';
import '../../../core/utils/app_alerts.dart';
import '../../../core/utils/ocr_scanner.dart';
import '../../../core/utils/text_extractor.dart';

// State manage karne ke liye ConsumerStatefulWidget banaya hai
class AddDocumentScreen extends ConsumerStatefulWidget {
  const AddDocumentScreen({super.key});

  @override
  ConsumerState<AddDocumentScreen> createState() => _AddDocumentScreenState();
}

class _AddDocumentScreenState extends ConsumerState<AddDocumentScreen> {
  final TextEditingController titleController = TextEditingController();
  String? selectedFilePath;

  // 1. Add these category variables
  String selectedCategory = 'General';
  final List<String> categories = [
    'General',
    'ID Proof',
    'Finance',
    'Medical',
    'Education',
  ];

  // Loading state for save button
  bool isSaving = false;

  // SMART TEXT EXTRACTOR: Routes the file to the correct reader
  Future<String> extractTextFromFile(String filePath) async {
    final file = File(filePath);
    final extension = filePath.split('.').last.toLowerCase();
    String extractedText = '';

    try {
      if (extension == 'pdf') {
        // Read PDF bytes and limit to first 3 pages for performance
        final bytes = await file.readAsBytes();
        final PdfDocument document = PdfDocument(inputBytes: bytes);
        final PdfTextExtractor extractor = PdfTextExtractor(document);

        final int pageLimit = document.pages.count > 3
            ? 3
            : document.pages.count;

        for (int i = 0; i < pageLimit; i++) {
          extractedText +=
              '${extractor.extractText(startPageIndex: i, endPageIndex: i)} ';
        }

        document.dispose();
      } else if (extension == 'doc' || extension == 'docx') {
        // Read Word Document
        final bytes = await file.readAsBytes();
        extractedText = docxToText(bytes);
      } else if (['jpg', 'jpeg', 'png'].contains(extension)) {
        // Use your existing ML Kit scanner for images
        extractedText = await OcrScanner.extractText(filePath);
      }
    } catch (e) {
      debugPrint("Error reading file: $e");
    }

    return extractedText;
  }

  // Pick any allowed document type
  Future<void> pickDocument() async {
    fp.FilePickerResult? result = await fp.FilePicker.platform.pickFiles(
      type: fp.FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedFilePath = result.files.single.path!;

        if (titleController.text.isEmpty) {
          titleController.text = result.files.single.name;
        }
      });
    }
  }

  Future<void> saveDocument() async {
    if (titleController.text.isEmpty) {
      AppAlerts.showError(context, 'Title dalna zaroori hai!');
      return;
    }
    if (selectedFilePath == null) {
      AppAlerts.showError(context, 'Kripya ek document upload karein!');
      return;
    }

    // Start the loading state
    setState(() {
      isSaving = true;
    });

    try {
      // 4. Extract text using the smart router right before saving
      final extractedText = await TextExtractor.extractText(selectedFilePath!);
      //final extractedText = await extractTextFromFile(selectedFilePath!);

      final db = ref.read(databaseProvider);
      final newItem = VaultItem()
        ..title = titleController.text
        ..filePath = selectedFilePath!
        ..categoryName = selectedCategory
        ..ocrText =
            extractedText // 5. Save the scanned text to Isar
        ..createdAt = DateTime.now();

      await db.isar.writeTxn(() async {
        await db.isar.vaultItems.put(newItem);
      });

      if (!mounted) return;
      AppAlerts.showSuccess(context, 'Document saved successfully!');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      AppAlerts.showError(context, 'Failed to save: $e');
    } finally {
      // Stop the loading state
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Document')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Document Title (e.g. Aadhar Card)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                for (String category in categories)
                  DropdownMenuItem(value: category, child: Text(category)),
              ],
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    selectedCategory = newValue;
                  });
                }
              },
            ),
            const SizedBox(height: 20),

            // Upload Button
            OutlinedButton.icon(
              onPressed: pickDocument,
              icon: const Icon(Icons.upload_file),
              label: Text(
                selectedFilePath == null
                    ? 'Select Image/Document'
                    : 'Change Document',
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),

            if (selectedFilePath != null) ...[
              const SizedBox(height: 10),
              Text(
                'Selected: ${selectedFilePath!.split(RegExp(r'[/\\]')).last}',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],

            const Spacer(),

            // Save Button
            ElevatedButton(
              onPressed: isSaving ? null : saveDocument,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
              ),
              child: isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Save Document', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
