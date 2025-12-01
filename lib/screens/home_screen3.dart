import 'package:flutter/material.dart';
import 'event_screen.dart';
import 'calendar_screen.dart';
import 'profile_screen.dart';

class FamilyTreeScreen extends StatefulWidget {
  const FamilyTreeScreen({super.key});

  @override
  State<FamilyTreeScreen> createState() => _FamilyTreeScreenState();
}

class _FamilyTreeScreenState extends State<FamilyTreeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    FamilyTreeScreen(),
    EventScreen(),
    CalendarScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0
              ? "Cây Gia Đình"
              : _selectedIndex == 1
              ? "Sự kiện"
              : _selectedIndex == 2
              ? "Lịch"
              : "Hồ sơ",
        ),
        centerTitle: true,
      ),

      body: IndexedStack(index: _selectedIndex, children: _screens),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.family_restroom),
            label: "Trang chủ",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.event), label: "Sự kiện"),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "Lịch",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Tôi"),
        ],
      ),
    );
  }
}
