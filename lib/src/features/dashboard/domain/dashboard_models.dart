class DashboardSummary {
  final int totalPlants;
  final int upcomingTasks;
  final int activeConversations;
  final int marketplaceListings;

  DashboardSummary({
    required this.totalPlants,
    required this.upcomingTasks,
    required this.activeConversations,
    required this.marketplaceListings,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalPlants: json['total_plants'] as int,
      upcomingTasks: json['upcoming_tasks'] as int,
      activeConversations: json['active_conversations'] as int,
      marketplaceListings: json['marketplace_listings'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_plants': totalPlants,
      'upcoming_tasks': upcomingTasks,
      'active_conversations': activeConversations,
      'marketplace_listings': marketplaceListings,
    };
  }
}
