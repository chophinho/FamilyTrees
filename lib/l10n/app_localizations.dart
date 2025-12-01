import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'vi': {
      'app_name': 'Gia Phả',
      'family_tree': 'Gia phả',
      'add_member': 'Thêm thành viên',
      'edit_member': 'Sửa thành viên',
      'delete_member': 'Xóa thành viên',
      'search': 'Tìm kiếm',
      'settings': 'Cài đặt',
      'profile': 'Tài khoản',
      'logout': 'Đăng xuất',
      'login': 'Đăng nhập',
      'register': 'Đăng ký',
      'email': 'Email',
      'password': 'Mật khẩu',
      'name': 'Tên',
      'age': 'Tuổi',
      'gender': 'Giới tính',
      'male': 'Nam',
      'female': 'Nữ',
      'address': 'Địa chỉ',
      'contact': 'Liên hệ',
      'notes': 'Ghi chú',
      'save': 'Lưu',
      'cancel': 'Hủy',
      'confirm': 'Xác nhận',
      'no_members': 'Chưa có thành viên nào',
      'theme_color': 'Màu chủ đạo',
      'language': 'Ngôn ngữ',
      'dark_mode': 'Chế độ tối',
      'appearance': 'Giao diện',
      'general': 'Chung',
      'about': 'Về ứng dụng',
      'version': 'Phiên bản',
      'reset_settings': 'Đặt lại cài đặt',
    },
    'en': {
      'app_name': 'Family Tree',
      'family_tree': 'Family Tree',
      'add_member': 'Add Member',
      'edit_member': 'Edit Member',
      'delete_member': 'Delete Member',
      'search': 'Search',
      'settings': 'Settings',
      'profile': 'Profile',
      'logout': 'Logout',
      'login': 'Login',
      'register': 'Register',
      'email': 'Email',
      'password': 'Password',
      'name': 'Name',
      'age': 'Age',
      'gender': 'Gender',
      'male': 'Male',
      'female': 'Female',
      'address': 'Address',
      'contact': 'Contact',
      'notes': 'Notes',
      'save': 'Save',
      'cancel': 'Cancel',
      'confirm': 'Confirm',
      'no_members': 'No members yet',
      'theme_color': 'Theme Color',
      'language': 'Language',
      'dark_mode': 'Dark Mode',
      'appearance': 'Appearance',
      'general': 'General',
      'about': 'About',
      'version': 'Version',
      'reset_settings': 'Reset Settings',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['vi', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
