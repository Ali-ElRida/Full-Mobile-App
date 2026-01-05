import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:html' as html;

class PlanDetailPage extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;

  const PlanDetailPage({
    Key? key,
    required this.title,
    required this.description,
    required this.imagePath,
  }) : super(key: key);

  Future<void> downloadImage(BuildContext context) async {
    try {
      final image = html.ImageElement(src: imagePath);
      image.onLoad.listen((event) async {
        final canvas =
            html.CanvasElement(width: image.width, height: image.height);
        final context2d = canvas.context2D;
        context2d.drawImage(image, 0, 0);

        final dataUrl = canvas.toDataUrl('image/png');

        final anchor = html.AnchorElement(href: dataUrl)
          ..setAttribute("download", "$title.png")
          ..click();

        html.Url.revokeObjectUrl(dataUrl);
      });

      image.onError.listen((event) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load image for download.')),
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(title),
          backgroundColor: Colors.blueAccent,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Image.asset(
                imagePath,
                height: 250,
                fit: BoxFit.cover,
              ),
              const SizedBox(height: 20),
              Text(
                description,
                style: const TextStyle(fontSize: 16.0),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => downloadImage(context),
                icon: const Icon(Icons.download),
                label: const Text('Download Plan'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        ));
  }
}
