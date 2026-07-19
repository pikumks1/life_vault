import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:docx_to_text/docx_to_text.dart';
import 'ocr_scanner.dart';

class TextExtractor {
  static Future<String> extractText(String filePath) async {
    final file = File(filePath);
    final extension = filePath.split('.').last.toLowerCase();
    String extractedText = '';

    try {
      if (extension == 'pdf') {
        // 1. Read the PDF file bytes
        final bytes = await file.readAsBytes();

        // 2. Convert (rasterize) the first page [0] to a high-quality image (200 DPI)
        await for (final page in Printing.raster(bytes, pages: [0], dpi: 200)) {
          final imageBytes = await page.toPng();

          // 3. Save it temporarily
          final tempDir = await getTemporaryDirectory();
          final tempImagePath = '${tempDir.path}/temp_pdf_page.png';
          final tempImageFile = File(tempImagePath);
          await tempImageFile.writeAsBytes(imageBytes);

          // 4. Feed the perfect image to ML Kit
          extractedText = await OcrScanner.extractText(tempImagePath);

          // 5. Delete the temporary image to save space
          if (await tempImageFile.exists()) {
            await tempImageFile.delete();
          }

          break; // Stop after the first page
        }
      } else if (extension == 'doc' || extension == 'docx') {
        final bytes = await file.readAsBytes();
        extractedText = docxToText(bytes);
      } else if (['jpg', 'jpeg', 'png'].contains(extension)) {
        extractedText = await OcrScanner.extractText(filePath);
      }
    } catch (e) {
      debugPrint("Error reading file: $e");
    }

    return extractedText;
  }
}
