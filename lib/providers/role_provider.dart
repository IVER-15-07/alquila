// lib/providers/role_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppRole {
  explorer,
  agent,
}

class UserRoleNotifier extends Notifier<AppRole> {
  @override
  AppRole build() => AppRole.explorer;

  void setRole(AppRole role) {
    state = role;
  }

  void toggleRole() {
    state = state == AppRole.explorer ? AppRole.agent : AppRole.explorer;
  }
}

final userRoleProvider = NotifierProvider<UserRoleNotifier, AppRole>(
  UserRoleNotifier.new,
);