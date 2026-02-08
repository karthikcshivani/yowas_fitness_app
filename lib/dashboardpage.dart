import 'package:fitness_app/homepage.dart';
import 'package:fitness_app/profilepage.dart';
import 'package:fitness_app/settingspage.dart';
import 'package:fitness_app/loginpage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class Dashboard extends StatefulWidget {
  final Function(bool) onThemeChange;

  const Dashboard({super.key, required this.onThemeChange});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _selectedIndex = 0;
  bool _darkMode = false;

  final pages = const [HomePage(), ProfilePage(), SettingsPage()];

  final titles = ["Home Page", "My Exercise", "Settings Page"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(titles[_selectedIndex]),
        actions: [
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
        ],
      ),

      // ✅ Drawer Menu
      drawer: Drawer(
        child: Container(
          child: ListView(
            children: [
              UserAccountsDrawerHeader(
                accountName: const Text('karthik'),
                accountEmail: const Text('karthik@gmail.com'),
                currentAccountPicture: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text("My Exercise"),
                subtitle: const Text('tester'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 1);
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text("Settings Page"),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 2);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.exit_to_app),
                title: const Text('Logout'),
                onTap: () async {
                  // Close the drawer first
                  Navigator.pop(context);

                  // Clear stored login state and token
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('isLoggedIn');
                  await prefs.remove('authToken');

                  // Navigate to LoginPage and replace dashboard
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => LoginPage(
                        onLoginTheme: widget.onThemeChange,
                        onThemeChange: widget.onThemeChange,
                      ),
                    ),
                  );
                },
              ),
              SwitchListTile(
                title: const Text("Dark Mode"),
                value: _darkMode,
                onChanged: (value) {
                  setState(() => _darkMode = value);
                  widget.onThemeChange(value);
                },
              ),
            ],
          ),
        ),
      ),

      // ✅ Body
      body: Column(
        children: [
          Expanded(
            child: pages[_selectedIndex], // your existing page
          ),
        ],
      ),

      // ✅ Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.blue,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "My Exercise",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Settings",
          ),
        ],
      ),
    );
  }
}
