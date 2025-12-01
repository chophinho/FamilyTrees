import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return ListView(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      settings.primaryColor.withOpacity(0.8),
                      settings.primaryColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.settings, size: 48, color: Colors.white),
                    SizedBox(height: 12),
                    Text(
                      'Cài đặt ứng dụng',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tùy chỉnh giao diện và ngôn ngữ',
                      style: TextStyle(fontSize: 14, color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              _buildSectionHeader('Giao diện'),

              SwitchListTile(
                title: const Text('Chế độ tối'),
                subtitle: const Text('Bật chế độ giao diện tối'),
                value: settings.isDarkMode,
                onChanged: (value) {
                  settings.setDarkMode(value);
                },
                secondary: Icon(
                  settings.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  color: settings.primaryColor,
                ),
              ),

              ListTile(
                leading: Icon(Icons.palette, color: settings.primaryColor),
                title: const Text('Màu chủ đạo'),
                subtitle: const Text('Chọn màu sắc cho ứng dụng'),
                trailing: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: settings.primaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                  ),
                ),
                onTap: () => _showColorPicker(context, settings),
              ),

              const Divider(height: 32),

              _buildSectionHeader('Ngôn ngữ'),

              RadioListTile<String>(
                title: const Text('Tiếng Việt'),
                subtitle: const Text('Vietnamese'),
                value: 'vi',
                groupValue: settings.language,
                onChanged: (value) {
                  if (value != null) {
                    settings.setLanguage(value);
                  }
                },
                secondary: const Text('🇻🇳', style: TextStyle(fontSize: 24)),
              ),

              RadioListTile<String>(
                title: const Text('English'),
                subtitle: const Text('English'),
                value: 'en',
                groupValue: settings.language,
                onChanged: (value) {
                  if (value != null) {
                    settings.setLanguage(value);
                  }
                },
                secondary: const Text('🇬🇧', style: TextStyle(fontSize: 24)),
              ),

              const Divider(height: 32),

              _buildSectionHeader('Khác'),

              ListTile(
                leading: Icon(Icons.info, color: settings.primaryColor),
                title: const Text('Về ứng dụng'),
                subtitle: const Text('Phiên bản 1.0.0'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showAboutDialog(context),
              ),

              ListTile(
                leading: Icon(Icons.restore, color: settings.primaryColor),
                title: const Text('Đặt lại cài đặt'),
                subtitle: const Text('Khôi phục cài đặt mặc định'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showResetDialog(context, settings),
              ),

              const SizedBox(height: 32),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.preview, color: settings.primaryColor),
                            const SizedBox(width: 12),
                            const Text(
                              'Xem trước',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: settings.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Nút mẫu'),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () {},
                          child: const Text('Nút viền'),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: 0.7,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            settings.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  void _showColorPicker(BuildContext context, SettingsProvider settings) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chọn màu chủ đạo',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: SettingsProvider.availableColors.map((color) {
                final isSelected = settings.primaryColor == color;
                return GestureDetector(
                  onTap: () {
                    settings.setThemeColor(color);
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.black : Colors.grey.shade300,
                        width: isSelected ? 3 : 2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: color.withOpacity(0.5),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 32)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.family_restroom, color: Theme.of(context).primaryColor),
            const SizedBox(width: 12),
            const Text('Family Trees'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Phiên bản: 1.0.0'),
            SizedBox(height: 8),
            Text('Ứng dụng quản lý gia phả'),
            SizedBox(height: 8),
            Text('Được phát triển bởi Flutter'),
            SizedBox(height: 16),
            Text(
              '© 2025 Family Trees',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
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

  void _showResetDialog(BuildContext context, SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 12),
            Text('Đặt lại cài đặt'),
          ],
        ),
        content: const Text(
          'Bạn có chắc chắn muốn khôi phục tất cả cài đặt về mặc định?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              await settings.resetToDefault();
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Đã đặt lại cài đặt'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Đặt lại'),
          ),
        ],
      ),
    );
  }
}
