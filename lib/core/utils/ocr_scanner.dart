import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrScanner {
  static Future extractText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    // We use the Latin script, which covers English and standard alphanumeric characters
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);
      return recognizedText.text;
    } catch (e) {
      return ''; // Return empty string if scanning fails
    } finally {
      textRecognizer.close();
    }
  }
}
