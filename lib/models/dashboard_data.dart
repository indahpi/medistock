class DashboardData {
  final List<Map<String, Object?>> medicines;
  final List<Map<String, Object?>> mutations;
  final bool fromCache;
  final String? warning;

  const DashboardData({
    required this.medicines,
    required this.mutations,
    this.fromCache = false,
    this.warning,
  });

  List<Map<String, Object?>> get lowStock => medicines
      .where((m) => (m['stock'] as int) <= (m['minimumStock'] as int))
      .toList();

  List<Map<String, Object?>> get recentMutations => mutations.take(5).toList();
}
