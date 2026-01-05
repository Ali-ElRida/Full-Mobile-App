import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DietPlansPage extends StatefulWidget {
  const DietPlansPage({Key? key}) : super(key: key);

  @override
  _DietPlansPageState createState() => _DietPlansPageState();
}

class _DietPlansPageState extends State<DietPlansPage> {
  bool isLoading = true;
  List<Map<String, String>> dietPlans = [];

  @override
  void initState() {
    super.initState();
    _fetchDietPlans();
  }

  Future<void> _fetchDietPlans() async {
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      dietPlans = [
        {
          'title': 'Weight Loss Diet',
          'description': 'A diet for losing weight.',
          'image_url': 'http://mkah.atwebpages.com/assets/weight_loss.png',
        },
        {
          'title': 'Muscle Gain Diet',
          'description': 'Build muscle mass with this diet.',
          'image_url': 'http//mkah.atwebpages.com/assets/muscle_gain.png',
        },
      ];
      isLoading = false;
    });
  }

  void _downloadPlan(String planImageUrl) async {
    try {
      var response = await http.get(Uri.parse(planImageUrl));

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Download successful')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Download failed')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet Plans'),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : dietPlans.isEmpty
              ? const Center(child: Text('No diet plans available.'))
              : ListView.builder(
                  itemCount: dietPlans.length,
                  itemBuilder: (context, index) {
                    var plan = dietPlans[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      child: ListTile(
                        leading: Image.network(
                          plan['image_url']!,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.error),
                        ),
                        title: Text(plan['title']!),
                        subtitle: Text(plan['description']!),
                        trailing: IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () => _downloadPlan(plan['image_url']!),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
