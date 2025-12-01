import 'package:flutter/material.dart';

class MainMenu extends StatelessWidget {
  final Function(String) onSelected;

  const MainMenu({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: onSelected,
      itemBuilder: (BuildContext context) => [
        PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person, color: Colors.blue.shade700),
              const SizedBox(width: 12),
              const Text('Tài khoản'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'stats',
          child: Row(
            children: [
              Icon(Icons.bar_chart, color: Colors.orange),
              SizedBox(width: 12),
              Text('Thống kê'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'members',
          child: Row(
            children: [
              Icon(Icons.people, color: Colors.green),
              SizedBox(width: 12),
              Text('Danh sách thành viên'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings, color: Colors.grey),
              SizedBox(width: 12),
              Text('Cài đặt'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, color: Colors.red.shade400),
              const SizedBox(width: 12),
              const Text('Đăng xuất'),
            ],
          ),
        ),
      ],
    );
  }
}
