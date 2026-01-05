import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'widgets/main_navigation.dart';
import 'pages/training_plans_page.dart';
import 'pages/diet_plans_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const GymApp());
}

class GymApp extends StatelessWidget {
  const GymApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymApp',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const InitialPage(),
        '/login': (context) => const LoginPage(),
        '/main': (context) => const MainNavigation(),
        '/training-plans': (context) => const TrainingPlansPage(),
        '/diet-plans': (context) => const DietPlansPage(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

class InitialPage extends StatefulWidget {
  const InitialPage({Key? key}) : super(key: key);

  @override
  _InitialPageState createState() => _InitialPageState();
}

class _InitialPageState extends State<InitialPage> {
  bool isLoggedIn = false;
  bool isLoading = true;

  Future<void> checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isLoggedIn = prefs.containsKey('user_id');
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else {
      return isLoggedIn ? const MainNavigation() : const LoginPage();
    }
  }
}
