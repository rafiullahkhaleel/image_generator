import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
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
  bool _isSaving = false;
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

  Future<void> _saveImageToGallery() async {
    if (imageBytes == null) return;

    setState(() => _isSaving = true);

    try {
      // Check and request permission
      final hasAccess = await Gal.hasAccess(toAlbum: false);
      if (!hasAccess) {
        await Gal.requestAccess(toAlbum: false);
      }

      // Save image bytes directly to gallery
      await Gal.putImageBytes(imageBytes!);

      if (mounted) {
        _showSnackBar("✅ Image saved to gallery!");
      }
    } on GalException catch (e) {
      if (mounted) {
        _showSnackBar("Failed to save: ${e.type.message}");
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
            if (error != null)
              Center(
                child: Column(
                  children: [
                    Text(error!),
                    TextButton(onPressed: generateImage, child: Text("Retry")),
                  ],
                ),
              ),
            if (imageBytes != null) ...[
              Expanded(
                child: Image.memory(imageBytes!, fit: BoxFit.cover),
              ),
              const SizedBox(height: 12),

              // 👇 Download button appears only when image is ready
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveImageToGallery,
                icon: _isSaving
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.download),
                label: Text(_isSaving ? "Saving..." : "Save to Gallery"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
