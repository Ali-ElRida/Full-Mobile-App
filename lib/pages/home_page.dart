import 'package:flutter/material.dart';
import '../widgets/custom_app_bar.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService apiService = ApiService();
  List<String> weekDays = [];
  List<DateTime> weekDates = [];

  Map<String, dynamic>? activeSubscription;
  bool isLoadingSubscription = true;

  @override
  void initState() {
    super.initState();
    _generateCurrentWeek();
    _fetchActiveSubscription();
  }

  void _generateCurrentWeek() {
    DateTime now = DateTime.now();

    DateTime monday = now.subtract(Duration(days: now.weekday - 1));
    setState(() {
      weekDays = List.generate(7, (index) {
        return DateFormat.E().format(monday.add(Duration(days: index)));
      });
      weekDates = List.generate(7, (index) {
        return monday.add(Duration(days: index));
      });
    });
  }

  Future<void> _fetchActiveSubscription() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('user_id');

    if (userId != null) {
      var response = await apiService.fetchActiveSubscription(userId);
      if (response['success']) {
        setState(() {
          activeSubscription = response['subscription'];
          isLoadingSubscription = false;
        });
      } else {
        setState(() {
          activeSubscription = null;
          isLoadingSubscription = false;
        });
      }
    } else {
      setState(() {
        activeSubscription = null;
        isLoadingSubscription = false;
      });
    }
  }

  Future<void> subscribe(String type) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('user_id');

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to subscribe.')),
      );
      return;
    }

    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Subscription'),
          content: Text('Do you want to subscribe for $type?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Subscribe'),
            ),
          ],
        );
      },
    );

    if (confirm != null && confirm) {
      var response = await apiService.addSubscription(userId, type);

      if (response['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'])),
        );

        _fetchActiveSubscription();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'])),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Home',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.0),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                      offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Week',
                    style: TextStyle(
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange),
                  ),
                  const SizedBox(height: 10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (index) {
                      return Column(
                        children: [
                          Text(
                            weekDays[index],
                            style: const TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.w600,
                                color: Colors.deepOrange),
                          ),
                          const SizedBox(height: 5.0),
                          Text(
                            DateFormat.MMMd().format(weekDates[index]),
                            style: const TextStyle(
                                fontSize: 14.0, color: Colors.grey),
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30.0),
            if (isLoadingSubscription)
              const Center(child: CircularProgressIndicator())
            else if (activeSubscription != null)
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.subscriptions, color: Colors.green),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Active Subscription: ${activeSubscription!['subscription_type']}',
                            style: const TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.green),
                          ),
                          const SizedBox(height: 5.0),
                          Text(
                            'Ends on: ${activeSubscription!['end_date']}',
                            style: const TextStyle(
                                fontSize: 14.0, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: Text(
                        'No active subscriptions. Please subscribe to access premium features.',
                        style:
                            const TextStyle(fontSize: 16.0, color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 30.0),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/training-plans');
              },
              icon: const Icon(Icons.fitness_center),
              label: const Text('View Training Plan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 20.0),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/diet-plans');
              },
              icon: const Icon(Icons.restaurant),
              label: const Text('View Diet Plan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 30.0),
            const Text(
              'Subscribe',
              style: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange),
            ),
            const SizedBox(height: 10.0),
            Column(
              children: [
                ListTile(
                  leading:
                      const Icon(Icons.calendar_today, color: Colors.orange),
                  title: const Text('1 Day Subscription'),
                  subtitle: const Text('Access all features for one day.'),
                  trailing: ElevatedButton(
                    onPressed: () => subscribe('1 Day'),
                    child: const Text('Subscribe'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading:
                      const Icon(Icons.calendar_view_month, color: Colors.blue),
                  title: const Text('1 Month Subscription'),
                  subtitle: const Text('Access all features for one month.'),
                  trailing: ElevatedButton(
                    onPressed: () => subscribe('1 Month'),
                    child: const Text('Subscribe'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading:
                      const Icon(Icons.calendar_view_day, color: Colors.purple),
                  title: const Text('1 Year Subscription'),
                  subtitle: const Text('Access all features for one year.'),
                  trailing: ElevatedButton(
                    onPressed: () => subscribe('1 Year'),
                    child: const Text('Subscribe'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
