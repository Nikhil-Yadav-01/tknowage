/// Pure Dart domain model representing an authenticated role from `/api/Auth/roles`.
class AuthRole {
  final int id;
  final String name;
  final String description;

  const AuthRole({
    required this.id,
    required this.name,
    this.description = '',
  });

  static String defaultDescriptionFor(String name) {
    switch (name.toLowerCase()) {
      case 'reader':
        return 'Browse, rent, and buy books from local hubs';
      case 'lister':
        return 'Lend or sell your personal books safely';
      case 'vendor':
        return 'Manage bookstore catalog, bulk inventory, and orders';
      case 'cafes':
        return 'Host book drop-off & reading hub pickup points';
      default:
        return '';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthRole &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}
