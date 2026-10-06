import 'package:flutter/material.dart';

import '../storage/token_store.dart';

/// بيانات المستخدم كما ترجع من السيرفر.
class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.phone,
    this.avatar,
    required this.role,
  });

  final int id;
  final String name;
  final String phone;
  final String? avatar;
  final String role; // user | admin

  bool get isAdmin => role == 'admin';

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        avatar: json['avatar']?.toString(),
        role: json['role']?.toString() ?? 'user',
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'phone': phone,
        'avatar': avatar,
        'role': role,
      };
}

/// حالة التطبيق العامة: المستخدم + الثيم.
class AppState extends ChangeNotifier {
  AppState._();

  static final AppState I = AppState._();

  AppUser? user;
  String? token;
  ThemeMode themeMode = ThemeMode.system;

  bool get isLoggedIn => token != null && token!.isNotEmpty;
  bool get isAdmin => user?.isAdmin ?? false;

  /// التحميل من التخزين المحلي (يُستدعى مرة في main).
  Future<void> load() async {
    token = await TokenStore.readToken();
    final Map<String, dynamic>? userJson = await TokenStore.readUser();
    user = userJson == null ? null : AppUser.fromJson(userJson);

    final String theme = await TokenStore.readThemeMode();
    themeMode = switch (theme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setSession(String newToken, AppUser newUser) async {
    token = newToken;
    user = newUser;
    await TokenStore.writeSession(newToken, newUser.toJson());
    notifyListeners();
  }

  Future<void> updateUser(AppUser newUser) async {
    user = newUser;
    await TokenStore.writeSession(token, newUser.toJson());
    notifyListeners();
  }

  Future<void> logout() async {
    token = null;
    user = null;
    await TokenStore.writeSession(null, null);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await TokenStore.writeThemeMode(
      switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        _ => 'system',
      },
    );
    notifyListeners();
  }
}
