// import 'package:family_trees/screens/calendar_screen.dart';
// import 'package:family_trees/screens/event_screen.dart';
// import 'package:family_trees/screens/setting_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:graphview/GraphView.dart';
// import '../models/family_member.dart';
// import '../database/memberHelper.dart';
// import '../services/auth_service.dart';
// import './detail_screen.dart';
// import './add_member_screen.dart';
// import './profile_screen.dart';
// import './login_screen.dart';
// import '../services/auth_service.dart';
// import '../services/sync_service.dart';

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(home: MainNavigationScreen());
//   }
// }

// // Main Navigation Screen với Bottom Nav Bar
// class MainNavigationScreen extends StatefulWidget {
//   const MainNavigationScreen({super.key});

//   @override
//   State<MainNavigationScreen> createState() => _MainNavigationScreenState();
// }

// class _MainNavigationScreenState extends State<MainNavigationScreen> {
//   int _selectedIndex = 0;

//   final List<Widget> _screens = [
//     const FamilyTreeScreen(),
//     EventScreen(),
//     CalendarScreen(),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _screens[_selectedIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _selectedIndex,
//         onTap: (index) {
//           setState(() {
//             _selectedIndex = index;
//           });
//         },
//         items: const [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.account_tree),
//             label: 'Gia phả',
//           ),
//           BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Sự kiện'),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.calendar_today),
//             label: 'Lịch',
//           ),
//         ],
//         selectedItemColor: Colors.blue,
//         unselectedItemColor: Colors.grey,
//       ),
//     );
//   }
// }

// class FamilyTreeScreen extends StatefulWidget {
//   const FamilyTreeScreen({super.key});

//   @override
//   State<FamilyTreeScreen> createState() => _FamilyTreeScreenState();
// }

// class _FamilyTreeScreenState extends State<FamilyTreeScreen> {
//   final Graph graph = Graph()..isTree = true;
//   final BuchheimWalkerConfiguration builder = BuchheimWalkerConfiguration()
//     ..siblingSeparation = 50
//     ..levelSeparation = 100
//     ..subtreeSeparation = 50
//     ..orientation = BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM;

//   final AuthService _authService = AuthService();
//   bool _isLoading = true;
//   bool _isSyncing = true;
//   List<FamilyMember> _members = [];
//   String? _userId;

//   @override
//   void initState() {
//     super.initState();
//     _userId = _authService.currentUser?.uid;
//     _loadMembers();
//   }

//   Future<void> _loadMembers() async {
//     final members = await MemberHelper.instance.getAllMembers();

//     setState(() {
//       _members = members;
//       _isLoading = false;
//       _buildGraph();
//     });
//   }

//   void _buildGraph() {
//     graph.nodes.clear();
//     graph.edges.clear();

//     final nodeMap = <int, Node>{};
//     final spousePairs = <int, int>{}; // 💍 Lưu cặp vợ/chồng để nối ngang

//     // 🔹 1. Tạo node cho tất cả thành viên
//     for (var i = 0; i < _members.length; i++) {
//       final member = _members[i];
//       final node = Node.Id(member.id ?? i);
//       node.key = ValueKey(member);
//       nodeMap[member.id ?? i] = node;
//       graph.addNode(node);
//     }

//     // 🔹 2. Thêm các cạnh cha–con
//     for (var member in _members) {
//       final parentId = member.parentId;
//       if (parentId != null &&
//           nodeMap.containsKey(parentId) &&
//           nodeMap.containsKey(member.id)) {
//         graph.addEdge(nodeMap[parentId]!, nodeMap[member.id]!);
//       }

//       // 🔹 3. Lưu các cặp vợ/chồng (tránh trùng ngược lại)
//       if (member.spouseId != null &&
//           nodeMap.containsKey(member.spouseId) &&
//           !spousePairs.containsKey(member.spouseId)) {
//         spousePairs[member.id!] = member.spouseId!;
//       }
//     }

//     // 🔹 4. Thêm cạnh vợ–chồng (ngang)
//     spousePairs.forEach((id1, id2) {
//       if (nodeMap.containsKey(id1) && nodeMap.containsKey(id2)) {
//         // chỉ tạo 1 chiều để tránh vòng lặp
//         graph.addEdge(nodeMap[id1]!, nodeMap[id2]!);
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final user = _authService.currentUser;

//     if (_isLoading) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Gia phả"),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//         actions: [
//           // Nút tìm kiếm
//           IconButton(
//             icon: const Icon(Icons.search),
//             onPressed: () {
//               _showSearchDialog();
//             },
//             tooltip: 'Tìm kiếm',
//           ),

//           // Menu dropdown
//           PopupMenuButton<String>(
//             icon: const Icon(Icons.more_vert),
//             onSelected: (value) {
//               _handleMenuAction(value);
//             },
//             itemBuilder: (BuildContext context) => [
//               PopupMenuItem(
//                 value: 'profile',
//                 child: Row(
//                   children: [
//                     Icon(Icons.person, color: Colors.blue.shade700),
//                     const SizedBox(width: 12),
//                     const Text('Tài khoản'),
//                   ],
//                 ),
//               ),
//               const PopupMenuItem(
//                 value: 'stats',
//                 child: Row(
//                   children: [
//                     Icon(Icons.bar_chart, color: Colors.orange),
//                     SizedBox(width: 12),
//                     Text('Thống kê'),
//                   ],
//                 ),
//               ),
//               const PopupMenuItem(
//                 value: 'members',
//                 child: Row(
//                   children: [
//                     Icon(Icons.people, color: Colors.green),
//                     SizedBox(width: 12),
//                     Text('Danh sách thành viên'),
//                   ],
//                 ),
//               ),
//               const PopupMenuDivider(),
//               const PopupMenuItem(
//                 value: 'settings',
//                 child: Row(
//                   children: [
//                     Icon(Icons.settings, color: Colors.grey),
//                     SizedBox(width: 12),
//                     Text('Cài đặt'),
//                   ],
//                 ),
//               ),
//               PopupMenuItem(
//                 value: 'logout',
//                 child: Row(
//                   children: [
//                     Icon(Icons.logout, color: Colors.red.shade400),
//                     const SizedBox(width: 12),
//                     const Text('Đăng xuất'),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),

//       body: _members.isEmpty
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.family_restroom,
//                     size: 100,
//                     color: Colors.grey.shade300,
//                   ),
//                   const SizedBox(height: 20),
//                   const Text(
//                     "Chưa có thành viên nào",
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.grey,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   const Text(
//                     "Nhấn nút bên dưới để thêm thành viên đầu tiên",
//                     textAlign: TextAlign.center,
//                     style: TextStyle(fontSize: 16, color: Colors.grey),
//                   ),
//                 ],
//               ),
//             )
//           : LayoutBuilder(
//               builder: (context, constraints) {
//                 return InteractiveViewer(
//                   constrained: false,
//                   boundaryMargin: const EdgeInsets.all(200),
//                   minScale: 0.1,
//                   maxScale: 5.0,
//                   child: SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: SingleChildScrollView(
//                       scrollDirection: Axis.vertical,
//                       child: SizedBox(
//                         width: 2000,
//                         height: 2000,
//                         child: GraphView(
//                           graph: graph,
//                           algorithm: BuchheimWalkerAlgorithm(
//                             builder,
//                             TreeEdgeRenderer(builder),
//                           ),
//                           paint: Paint()
//                             ..color = Colors.grey
//                             ..strokeWidth = 1.5
//                             ..style = PaintingStyle.stroke,
//                           builder: (Node node) {
//                             final member =
//                                 (node.key as ValueKey).value as FamilyMember;
//                             return _buildMemberNode(member);
//                           },
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//       floatingActionButton: _members.isEmpty
//           ? FloatingActionButton.extended(
//               onPressed: () async {
//                 final result = await Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const AddMemberScreen()),
//                 );
//                 if (result == true) {
//                   _loadMembers();
//                 }
//               },
//               icon: const Icon(Icons.add),
//               label: const Text('Thêm thành viên'),
//             )
//           : null,
//     );
//   }

//   // Thêm vào _FamilyTreeScreenState (trước dấu } cuối cùng của class)
//   Widget _buildMemberNode(FamilyMember member) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => DetailScreen(member: member)),
//         );
//       },
//       onLongPress: () {
//         // Nếu bạn chưa có _showMemberOptions, thay bằng hàm khác hoặc để trống
//         if (mounted) _showMemberOptions(member);
//       },
//       child: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           color: Colors.white,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.withOpacity(0.3),
//               blurRadius: 4,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             CircleAvatar(
//               backgroundImage: NetworkImage(member.avatarUrl),
//               radius: 30,
//             ),
//             const SizedBox(height: 8),
//             Text(
//               member.name,
//               textAlign: TextAlign.center,
//               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Hiển thị options cho member
//   void _showMemberOptions(FamilyMember member) {
//     showModalBottomSheet(
//       context: context,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//       ),
//       builder: (context) => Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const SizedBox(height: 12),
//           Container(
//             width: 40,
//             height: 4,
//             decoration: BoxDecoration(
//               color: Colors.grey.shade300,
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),
//           const SizedBox(height: 12),
//           ListTile(
//             leading: const Icon(Icons.visibility, color: Colors.blue),
//             title: const Text("Xem chi tiết"),
//             onTap: () {
//               Navigator.pop(context);
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => DetailScreen(member: member)),
//               );
//             },
//           ),
//           ListTile(
//             leading: const Icon(Icons.add, color: Colors.green),
//             title: const Text("Thêm con"),
//             onTap: () async {
//               Navigator.pop(context);
//               final result = await Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => AddMemberScreen(parentId: member.id),
//                 ),
//               );
//               if (result == true) {
//                 _loadMembers();
//               }
//             },
//           ),
//           ListTile(
//             leading: const Icon(Icons.add, color: Colors.green),
//             title: const Text("Thêm vợ/chồng"),
//             onTap: () async {
//               Navigator.pop(context);
//               final result = await Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => AddMemberScreen(spouseId: member.id),
//                 ),
//               );
//               if (result == true) {
//                 _loadMembers();
//               }
//             },
//           ),
//           ListTile(
//             leading: const Icon(Icons.edit, color: Colors.orange),
//             title: const Text("Sửa thông tin"),
//             onTap: () async {
//               Navigator.pop(context);
//               final result = await Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => AddMemberScreen(editMember: member),
//                 ),
//               );
//               if (result == true) {
//                 _loadMembers();
//               }
//             },
//           ),
//           ListTile(
//             leading: const Icon(Icons.delete, color: Colors.red),
//             title: const Text("Xóa"),
//             onTap: () async {
//               Navigator.pop(context);
//               _confirmDelete(member);
//             },
//           ),
//           const SizedBox(height: 12),
//         ],
//       ),
//     );
//   }

//   // Xác nhận xóa
//   void _confirmDelete(FamilyMember member) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Xác nhận xóa'),
//         content: Text('Bạn có chắc chắn muốn xóa ${member.name}?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Hủy'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               await MemberHelper.instance.deleteMember(member.id!);
//               _loadMembers();
//               if (!mounted) return;
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text('Đã xóa ${member.name}'),
//                   backgroundColor: Colors.green,
//                 ),
//               );
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               foregroundColor: Colors.white,
//             ),
//             child: const Text('Xóa'),
//           ),
//         ],
//       ),
//     );
//   }

//   // Xử lý các action từ menu
//   void _handleMenuAction(String value) {
//     switch (value) {
//       case 'profile':
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => const ProfileScreen()),
//         );
//         break;
//       case 'stats':
//         _showStatistics();
//         break;
//       case 'members':
//         _showMembersList();
//         break;
//       case 'settings':
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => SettingsScreen()),
//         );
//         break;
//       case 'logout':
//         _showLogoutDialog();
//         break;
//     }
//   }

//   // Hiển thị dialog tìm kiếm
//   void _showSearchDialog() {
//     showDialog(
//       context: context,
//       builder: (context) {
//         String searchQuery = '';
//         return AlertDialog(
//           title: const Text('Tìm kiếm thành viên'),
//           content: TextField(
//             autofocus: true,
//             decoration: const InputDecoration(
//               hintText: 'Nhập tên...',
//               prefixIcon: Icon(Icons.search),
//             ),
//             onChanged: (value) {
//               searchQuery = value;
//             },
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Hủy'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 // TODO: Implement search
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text('Tìm kiếm: $searchQuery')),
//                 );
//               },
//               child: const Text('Tìm'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   // Hiển thị danh sách thành viên
//   void _showMembersList() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//       ),
//       builder: (context) => DraggableScrollableSheet(
//         initialChildSize: 0.7,
//         minChildSize: 0.5,
//         maxChildSize: 0.95,
//         expand: false,
//         builder: (context, scrollController) {
//           return Column(
//             children: [
//               const SizedBox(height: 12),
//               Container(
//                 width: 40,
//                 height: 4,
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade300,
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               ),
//               const Padding(
//                 padding: EdgeInsets.all(16),
//                 child: Text(
//                   'Danh sách thành viên',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//               ),
//               Expanded(
//                 child: ListView.builder(
//                   controller: scrollController,
//                   itemCount: _members.length,
//                   itemBuilder: (context, index) {
//                     final member = _members[index];
//                     return ListTile(
//                       leading: CircleAvatar(
//                         backgroundImage: NetworkImage(member.avatarUrl),
//                       ),
//                       title: Text(member.name),
//                       subtitle: Text('${member.age} tuổi'),
//                       trailing: const Icon(Icons.chevron_right),
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => DetailScreen(member: member),
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   // Hiển thị thống kê
//   void _showStatistics() {
//     final maleCount = _members.where((m) => m.gender == 'Nam').length;
//     final femaleCount = _members.where((m) => m.gender == 'Nữ').length;
//     final avgAge = _members.isEmpty
//         ? 0
//         : _members.map((m) => m.age).reduce((a, b) => a + b) / _members.length;

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Thống kê gia đình'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Tổng số thành viên: ${_members.length}'),
//             const SizedBox(height: 8),
//             Text('Nam: $maleCount'),
//             Text('Nữ: $femaleCount'),
//             const SizedBox(height: 8),
//             Text('Tuổi trung bình: ${avgAge.toStringAsFixed(1)}'),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Đóng'),
//           ),
//         ],
//       ),
//     );
//   }

//   // Dialog đăng xuất
//   void _showLogoutDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             Icon(Icons.logout, color: Colors.red.shade400),
//             const SizedBox(width: 12),
//             const Text('Đăng xuất'),
//           ],
//         ),
//         content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Hủy'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(context);

//               showDialog(
//                 context: context,
//                 barrierDismissible: false,
//                 builder: (context) =>
//                     const Center(child: CircularProgressIndicator()),
//               );

//               await _authService.signOut();

//               if (!mounted) return;
//               Navigator.pop(context);

//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(builder: (context) => const LoginScreen()),
//                 (route) => false,
//               );
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red.shade400,
//               foregroundColor: Colors.white,
//             ),
//             child: const Text('Đăng xuất'),
//           ),
//         ],
//       ),
//     );
//   }
// }
