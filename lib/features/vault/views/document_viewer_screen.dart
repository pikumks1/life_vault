import 'dart:io';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:open_filex/open_filex.dart'; // Docx ke liye
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart'; // XFile ke liye sahi import

class DocumentViewerScreen extends StatelessWidget {
  final String filePath;
  final String title;

  const DocumentViewerScreen({
    super.key,
    required this.filePath,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final extension = filePath.split('.').last.toLowerCase();

    // Agar Docx hai, toh hum app mein open karne ke bajaye OS ko bolenge open kare
    if (extension == 'doc' || extension == 'docx') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        OpenFilex.open(filePath);
        Navigator.pop(context); // Viewer screen se wapas aa jao
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // PDF aur Images ke liye Viewer
    Widget viewer;
    if (extension == 'pdf') {
      viewer = SfPdfViewer.file(File(filePath));
    } else {
      viewer =
          InteractiveViewer(child: Center(child: Image.file(File(filePath))));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share or Download',
            onPressed: () async {
              // Naya SharePlus API jo share_plus ke latest version me zaroori hai
              await SharePlus.instance.share(
                ShareParams(
                  files: [XFile(filePath)],
                  text: 'Sharing document: $title',
                ),
              );
            },
          ),
        ],
      ),
      body: viewer,
    );
  }
}
