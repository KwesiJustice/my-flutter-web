enum UserRole { admin, cashier, customer }

extension UserRoleExtension on UserRole {
  String get name => toString().split('.').last;

  String get authorityLevel {
    switch (this) {
      case UserRole.admin:
        return 'High';
      case UserRole.cashier:
        return 'Medium';
      case UserRole.customer:
        return 'Low';
    }
  }

  static UserRole fromString(String? role) {
    switch (role) {
      case 'admin':
        return UserRole.admin;
      case 'cashier':
        return UserRole.cashier;
      case 'customer':
        return UserRole.customer;
      default:
        return UserRole.customer;
    }
  }
}
