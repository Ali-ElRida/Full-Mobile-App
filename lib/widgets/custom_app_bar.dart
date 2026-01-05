import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../pages/personal_info_page.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;

  const CustomAppBar({
    Key? key,
    required this.title,
    this.showBackButton = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: showBackButton
          ? IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(),
            )
          : Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.asset(
                'assets/gym.png',
                width: 200,
                height: 200,
              ),
            ),
      title: Text(title),
      centerTitle: true,
      titleTextStyle: TextStyle(color: Colors.white),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.fitness_center,
            color: Colors.white,
          ),
          tooltip: 'Training Plans',
          onPressed: () {
            Navigator.pushNamed(context, '/training-plans');
          },
        ),
        IconButton(
          icon: const Icon(
            Icons.restaurant,
            color: Colors.white,
          ),
          tooltip: 'Diet Plans',
          onPressed: () {
            Navigator.pushNamed(context, '/diet-plans');
          },
        ),
        IconButton(
          icon: const Icon(
            Icons.person,
            color: Colors.white,
          ),
          tooltip: 'Personal Info',
          onPressed: () async {
            SharedPreferences prefs = await SharedPreferences.getInstance();
            int? userId = prefs.getInt('user_id');

            if (userId != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PersonalInfoPage(userId: userId),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Please log in to view personal info.')),
              );
            }
          },
        ),
        IconButton(
          icon: const Icon(
            Icons.logout,
            color: Colors.white,
          ),
          tooltip: 'Logout',
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.clear();
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
      ],
      backgroundColor: Colors.deepOrange,
      elevation: 4.0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
