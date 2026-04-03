import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ImageGeneratorScreen extends StatefulWidget {
  const ImageGeneratorScreen({super.key});

  @override
  State<ImageGeneratorScreen> createState() => _ImageGeneratorScreenState();
}

class _ImageGeneratorScreenState extends State<ImageGeneratorScreen> {
  final TextEditingController _promptController = TextEditingController();
  Uint8List? imageBytes;
  String? error;
  bool _isLoading = false;
  Future<void> generateImage() async {
    final prompt = _promptController.text;
    if (prompt.isEmpty) return;
    setState(() {
      _isLoading = true;
      imageBytes = null;
      error = null;
    });
    try {
      final url = Uri.parse(
        "https://router.huggingface.co/hf-inference/models/stabilityai/stable-diffusion-xl-base-1.0",
      );
      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer ",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"inputs": prompt}),
      );
      if (response.statusCode == 200) {
        setState(() {
          imageBytes = response.bodyBytes;
        });
      } else {
        debugPrint("Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Exception: $e");
      error = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("AI Image Generator")),
      body: Padding(
        padding: .all(16),
        child: Column(
          children: [
            TextField(
              controller: _promptController,
              decoration: InputDecoration(
                hintText: "Describe image here...",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: generateImage,
              child: Text("Generate Image"),
            ),
            const SizedBox(height: 20),
            if (_isLoading) Center(child: CircularProgressIndicator()),
            if (error != null) Center(child: Column(
              children: [
                Text(error!),
                TextButton(onPressed: generateImage, child: Text("Retry"))
              ],
            )),
            if (imageBytes != null)
              Expanded(child: Image.memory(imageBytes!, fit: BoxFit.cover)),
          ],
        ),
      ),
    );
  }
}


