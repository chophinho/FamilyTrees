import 'package:family_trees/screens/ai_chat_screen.dart';
import 'package:family_trees/screens/calendar_screen.dart';
import 'package:family_trees/screens/event_screen.dart';
import 'package:family_trees/screens/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:graphview/GraphView.dart';
import '../models/family_member.dart';
import '../database/memberHelper.dart';
import '../services/auth_service.dart';
import './detail_screen.dart';
import './add_member_screen.dart';
import './profile_screen.dart';
import './login_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: MainNavigationScreen());
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const FamilyTreeScreen(),
    EventScreen(),
    CalendarScreen(),
    const AIChatScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.account_tree),
            label: 'Gia phả',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Sự kiện'),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Lịch',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.smart_toy),
            label: 'AI Chat',
          ),
        ],
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

class FamilyTreeScreen extends StatefulWidget {
  const FamilyTreeScreen({super.key});

  @override
  State<FamilyTreeScreen> createState() => _FamilyTreeScreenState();
}

class _FamilyTreeScreenState extends State<FamilyTreeScreen> {
  final Graph graph = Graph()..isTree = true;
  final BuchheimWalkerConfiguration builder = BuchheimWalkerConfiguration()
    ..siblingSeparation = 50
    ..levelSeparation = 100
    ..subtreeSeparation = 50
    ..orientation = BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM;

  final AuthService _authService = AuthService.instance;
  bool _isLoading = true;
  List<FamilyMember> _members = [];

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    final String userId = AuthService.instance.currentUserId;
    final members = await MemberHelper.instance.getAllMembersByUser(userId);
    setState(() {
      _members = members;
      _isLoading = false;
      _buildGraph();
    });

    print('=== DANH SÁCH MEMBERS ===');
    for (var member in _members) {
      print(
        'ID: ${member.memberId}, Name: ${member.name}, ParentID: ${member.parentId}, SpouseID: ${member.spouseId}, Gender: ${member.gender}',
      );
    }
  }

  void _buildGraph() {
    graph.nodes.clear();
    graph.edges.clear();

    final nodeMap = <String, Node>{};

    for (var member in _members) {
      if (member.gender == 'Nữ' && member.spouseId != null) {
        final husbandExists = _members.any(
          (m) => m.memberId == member.spouseId,
        );
        if (husbandExists) {
          continue;
        }
      }

      final node = Node.Id(member.memberId!);
      node.key = ValueKey(member);
      nodeMap[member.memberId!] = node;
      graph.addNode(node);
    }

    for (var member in _members) {
      if (member.parentId != null && nodeMap.containsKey(member.parentId)) {
        if (nodeMap.containsKey(member.memberId)) {
          graph.addEdge(nodeMap[member.parentId]!, nodeMap[member.memberId]!);
        }
      }
    }
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String searchQuery = '';
        String searchType = 'name';

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Tìm kiếm thành viên'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tìm theo:',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: searchType,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'name', child: Text('Tên')),
                      DropdownMenuItem(value: 'age', child: Text('Tuổi')),
                      DropdownMenuItem(
                        value: 'gender',
                        child: Text('Giới tính'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        searchType = value!;
                        searchQuery = '';
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  if (searchType == 'name')
                    TextField(
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Nhập tên...',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        searchQuery = value;
                      },
                    )
                  else if (searchType == 'age')
                    TextField(
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Nhập tuổi...',
                        prefixIcon: Icon(Icons.cake),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        searchQuery = value;
                      },
                    )
                  else
                    Column(
                      children: [
                        RadioListTile<String>(
                          title: const Text('Nam'),
                          value: 'Nam',
                          groupValue: searchQuery,
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value!;
                            });
                          },
                        ),
                        RadioListTile<String>(
                          title: const Text('Nữ'),
                          value: 'Nữ',
                          groupValue: searchQuery,
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value!;
                            });
                          },
                        ),
                      ],
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);

                    if (searchQuery.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Vui lòng nhập thông tin tìm kiếm'),
                        ),
                      );
                      return;
                    }

                    await _performSearch(searchType, searchQuery);
                  },
                  child: const Text('Tìm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _performSearch(String searchType, String searchQuery) async {
    final userId = AuthService.instance.currentUserId;
    List<FamilyMember> results = [];

    try {
      switch (searchType) {
        case 'name':
          results = await MemberHelper.instance.searchMembersByName(
            userId,
            searchQuery,
          );
          break;

        case 'age':
          final age = int.tryParse(searchQuery);
          if (age != null) {
            final allMembers = await MemberHelper.instance.getAllMembersByUser(
              userId,
            );
            results = allMembers.where((m) => m.age == age).toList();
          }
          break;

        case 'gender':
          final allMembers = await MemberHelper.instance.getAllMembersByUser(
            userId,
          );
          results = allMembers.where((m) => m.gender == searchQuery).toList();
          break;
      }

      if (results.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Không tìm thấy kết quả')));
        return;
      }

      _showSearchResults(results);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi tìm kiếm: $e')));
    }
  }

  void _showSearchResults(List<FamilyMember> results) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kết quả tìm kiếm (${results.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final member = results[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage:
                            member.avatarUrl != null &&
                                member.avatarUrl!.isNotEmpty
                            ? NetworkImage(member.avatarUrl!)
                            : null,
                        backgroundColor: Colors.blue.shade100,
                        child:
                            member.avatarUrl == null ||
                                member.avatarUrl!.isEmpty
                            ? Text(
                                member.name[0].toUpperCase(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700,
                                ),
                              )
                            : null,
                      ),
                      title: Text(
                        member.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Row(
                        children: [
                          if (member.age != null) ...[
                            const Icon(
                              Icons.cake,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text('${member.age} tuổi'),
                            const SizedBox(width: 12),
                          ],
                          if (member.gender != null) ...[
                            Icon(
                              member.gender == 'Nam'
                                  ? Icons.male
                                  : Icons.female,
                              size: 14,
                              color: member.gender == 'Nam'
                                  ? Colors.blue
                                  : Colors.pink,
                            ),
                            const SizedBox(width: 4),
                            Text(member.gender!),
                          ],
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(member: member),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleMenuAction(String value) {
    switch (value) {
      case 'profile':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
        break;
      case 'stats':
        _showStatistics();
        break;
      case 'members':
        _showMembersList();
        break;
      case 'settings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SettingsScreen()),
        );
        break;
      case 'logout':
        _showLogoutDialog();
        break;
    }
  }

  void _showStatistics() {
    final maleCount = _members.where((m) => m.gender == 'Nam').length;
    final femaleCount = _members.where((m) => m.gender == 'Nữ').length;
    final avgAge = _members.isEmpty
        ? 0
        : _members.map((m) => m.age ?? 0).reduce((a, b) => a + b) /
              _members.length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thống kê gia đình'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tổng số thành viên: ${_members.length}'),
            const SizedBox(height: 8),
            Text('Nam: $maleCount'),
            Text('Nữ: $femaleCount'),
            const SizedBox(height: 8),
            Text('Tuổi trung bình: ${avgAge.toStringAsFixed(1)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red.shade400),
            const SizedBox(width: 12),
            const Text('Đăng xuất'),
          ],
        ),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) =>
                    const Center(child: CircularProgressIndicator()),
              );

              await _authService.signOut();

              if (!mounted) return;
              Navigator.pop(context);

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  void _showMembersList() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Danh sách thành viên',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: _members.length,
                  itemBuilder: (context, index) {
                    final member = _members[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(member.avatarUrl ?? ''),
                      ),
                      title: Text(member.name),
                      subtitle: Text('${member.age} tuổi'),

                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(member: member),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteMemberRecursively(String memberId) async {
    final db = await MemberHelper.instance;
    final children = _members.where((m) => m.parentId == memberId).toList();

    for (final child in children) {
      await _deleteMemberRecursively(child.memberId!);
    }

    await db.deleteMember(memberId);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Gia phả"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              _showSearchDialog();
            },
            tooltip: 'Tìm kiếm',
          ),

          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              _handleMenuAction(value);
            },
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
          ),
        ],
      ),
      body: _members.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.family_restroom,
                    size: 100,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Chưa có thành viên nào",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Nhấn nút bên dưới để thêm thành viên đầu tiên",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : InteractiveViewer(
              constrained: false,
              boundaryMargin: const EdgeInsets.all(100),
              minScale: 0.01,
              maxScale: 5.6,
              child: GraphView(
                graph: graph,
                algorithm: BuchheimWalkerAlgorithm(
                  builder,
                  TreeEdgeRenderer(builder),
                ),
                paint: Paint()
                  ..color = Colors.grey
                  ..strokeWidth = 1.5
                  ..style = PaintingStyle.stroke,
                builder: (Node node) {
                  final member = (node.key as ValueKey).value as FamilyMember;

                  FamilyMember? spouse;
                  if (member.spouseId != null) {
                    try {
                      spouse = _members.firstWhere(
                        (m) => m.memberId == member.spouseId,
                      );
                    } catch (e) {
                      spouse = null;
                    }
                  }

                  if (spouse != null) {
                    return _buildCoupleNode(member, spouse);
                  }

                  return _buildSingleNode(member);
                },
              ),
            ),

      floatingActionButton: _members.isEmpty
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddMemberScreen()),
                );
                if (result == true) _loadMembers();
              },
              icon: const Icon(Icons.add),
              label: const Text('Thêm thành viên'),
            )
          : null,
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.family_restroom, size: 100, color: Colors.grey.shade300),
          const SizedBox(height: 20),
          const Text(
            "Chưa có thành viên nào",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Nhấn nút bên dưới để thêm thành viên đầu tiên",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberNode(FamilyMember member) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(member: member)),
        );
      },
      onLongPress: () => _showMemberOptions(member),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(member.avatarUrl ?? ''),
                  radius: 30,
                ),
                if (member.spouseId != null)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.pink,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.favorite,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              member.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleNode(FamilyMember member) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(member: member)),
        );
      },
      onLongPress: () {
        _showMemberOptions(member);
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(member.avatarUrl ?? ''),
                  radius: 30,
                ),
                if (member.spouseId != null)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.pink,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.favorite,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              member.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoupleNode(FamilyMember husband, FamilyMember wife) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(member: husband),
                ),
              );
            },
            onLongPress: () {
              _showMemberOptions(husband);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(husband.avatarUrl ?? ''),
                  radius: 30,
                ),
                const SizedBox(height: 8),
                Text(
                  husband.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.favorite, color: Colors.pink, size: 20),
          ),

          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailScreen(member: wife)),
              );
            },
            onLongPress: () {
              _showMemberOptions(wife);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(wife.avatarUrl ?? ''),
                  radius: 30,
                ),
                const SizedBox(height: 8),
                Text(
                  wife.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMemberOptions(FamilyMember member) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.visibility, color: Colors.blue),
            title: const Text("Xem chi tiết"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailScreen(member: member)),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.add, color: Colors.green),
            title: const Text("Thêm con"),
            onTap: () async {
              Navigator.pop(context);
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddMemberScreen(parentId: member.memberId),
                ),
              );
              if (result == true) {
                _loadMembers();
              }
            },
          ),

          if (member.spouseId == null || member.spouseId!.isEmpty)
            ListTile(
              leading: const Icon(Icons.add, color: Colors.green),
              title: const Text("Thêm vợ/chồng"),
              onTap: () async {
                Navigator.pop(context);
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddMemberScreen(spouseId: member.memberId),
                  ),
                );
                if (result == true) {
                  _loadMembers();
                }
              },
            ),

          if (member.spouseId != null && member.spouseId!.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.favorite, color: Colors.pink),
              title: const Text("Xem vợ/chồng"),
              onTap: () async {
                Navigator.pop(context);

                final spouse = _members.firstWhere(
                  (m) => m.memberId == member.spouseId,
                  orElse: () => member,
                );

                if (spouse.memberId != member.memberId) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailScreen(member: spouse),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Không tìm thấy thông tin vợ/chồng'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
              },
            ),

          ListTile(
            leading: const Icon(Icons.edit, color: Colors.orange),
            title: const Text("Sửa thông tin"),
            onTap: () async {
              Navigator.pop(context);
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddMemberScreen(editMember: member),
                ),
              );
              if (result == true) {
                _loadMembers();
              }
            },
          ),

          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text("Xóa"),
            onTap: () async {
              Navigator.pop(context);
              _confirmDelete(member);
            },
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }

  void _confirmDelete(FamilyMember member) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(
          'Bạn có chắc chắn muốn xóa ${member.name} và toàn bộ con cháu của họ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await _deleteMemberRecursively(member.memberId!);
              _loadMembers();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Đã xóa ${member.name} và con cháu'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
