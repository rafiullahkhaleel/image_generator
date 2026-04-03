import 'package:flutter/material.dart';
import 'package:image_generator/image_generator_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const ImageGeneratorScreen(),
    );
  }
}




















































//https://router.huggingface.co/inference/stabilityai/stable-diffusion-2