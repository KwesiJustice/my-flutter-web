import 'package:flutter/material.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:provider/provider.dart';

/// Widget that shows [child] only if the user has the required [role].
class RoleBasedWidget extends StatelessWidget {

  const RoleBasedWidget({
    super.key,
    required this.requiredRole,
    required this.child,
    this.fallback,
  });
  final String requiredRole;
  final Widget child;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    if (userProvider.roles.contains(requiredRole)) {
      return child;
    } else {
      return fallback ?? const SizedBox.shrink();
    }
  }
}
