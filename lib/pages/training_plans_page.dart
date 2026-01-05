import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TrainingPlansPage extends StatefulWidget {
  const TrainingPlansPage({Key? key}) : super(key: key);

  @override
  _TrainingPlansPageState createState() => _TrainingPlansPageState();
}

class _TrainingPlansPageState extends State<TrainingPlansPage> {
  bool isLoading = true;
  List<Map<String, String>> trainingPlans = [];

  @override
  void initState() {
    super.initState();
    _fetchTrainingPlans();
  }

  Future<void> _fetchTrainingPlans() async {
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      trainingPlans = [
        {
          'title': 'Chest Workout',
          'description': 'A great chest workout.',
          'image_url': 'http://mkah.atwebpages.com/assets/chest.png',
        },
        {
          'title': 'Leg Day',
          'description': 'Build stronger legs.',
          'image_url': 'http://mkah.atwebpages.com/assets/leg_day.png',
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
        title: const Text('Training Plans'),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : trainingPlans.isEmpty
              ? const Center(child: Text('No training plans available.'))
              : ListView.builder(
                  itemCount: trainingPlans.length,
                  itemBuilder: (context, index) {
                    var plan = trainingPlans[index];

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
