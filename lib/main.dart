import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/watchlist_screen.dart';
import 'screens/add_item_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/edit_screen.dart';
import 'screens/profile_screen.dart';

void main() => runApp(const WatchLogApp());

class WatchLogApp extends StatelessWidget {
  const WatchLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WatchLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/':         (context) => const SplashScreen(),
        '/login':    (context) => const LoginScreen(),
        '/home':     (context) => const MainScreen(),
        '/watchlist':(context) => const WatchlistScreen(),
        '/add':      (context) => const AddItemScreen(),
        '/detail':   (context) => const DetailScreen(),
        '/edit':     (context) => const EditScreen(),
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    const screens = [
      DashboardScreen(),
      WatchlistScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      floatingActionButton: _index != 2
          ? FloatingActionButton(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              onPressed: () async {
                await Navigator.pushNamed(context, '/add');
                setState(() {});
              },
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined),  activeIcon: Icon(Icons.home),   label: 'Ana Sayfa'),
          BottomNavigationBarItem(icon: Icon(Icons.list_outlined),  activeIcon: Icon(Icons.list),   label: 'Liste'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
