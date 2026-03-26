import 'dart:typed_data';
import 'dart:io' show File; // Only used for mobile
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PDFScreen(),
    );
  }
}

class PDFScreen extends StatefulWidget {
  const PDFScreen({super.key});

  @override
  State<PDFScreen> createState() => _PDFScreenState();
}

class _PDFScreenState extends State<PDFScreen> {
  Uint8List? pdfBytes;
  String? filePath;

  Future<void> pickPDF() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true, // 🔥 important for web
    );

    if (result != null) {
      final file = result.files.single;

      if (kIsWeb) {
        // ✅ Web
        setState(() {
          pdfBytes = file.bytes;
          filePath = null;
        });
      } else {
        // ✅ Android / iOS
        setState(() {
          filePath = file.path;
          pdfBytes = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (kIsWeb && pdfBytes != null) {
      body = SfPdfViewer.memory(pdfBytes!);
    } else if (!kIsWeb && filePath != null) {
      body = SfPdfViewer.file(File(filePath!));
    } else {
      body = const Center(child: Text("Select a PDF"));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("PDF Viewer"),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            onPressed: pickPDF,
          ),
        ],
      ),
      body: body,
      floatingActionButton: FloatingActionButton(
        onPressed: pickPDF,
        child: const Icon(Icons.add),
      ),
    );
  }
}