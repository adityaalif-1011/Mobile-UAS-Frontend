class DashboardStats {
  final int totalTickets;
  final int openTickets;
  final int assignedTickets;
  final int inProgressTickets;
  final int resolvedTickets;
  final int closedTickets;

  const DashboardStats({
    required this.totalTickets,
    required this.openTickets,
    required this.assignedTickets,
    required this.inProgressTickets,
    required this.resolvedTickets,
    required this.closedTickets,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalTickets: json['totalTickets'] as int? ?? 0,
      openTickets: json['openTickets'] as int? ?? 0,
      assignedTickets: json['assignedTickets'] as int? ?? 0,
      inProgressTickets: json['inProgressTickets'] as int? ?? 0,
      resolvedTickets: json['resolvedTickets'] as int? ?? 0,
      closedTickets: json['closedTickets'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalTickets': totalTickets,
      'openTickets': openTickets,
      'assignedTickets': assignedTickets,
      'inProgressTickets': inProgressTickets,
      'resolvedTickets': resolvedTickets,
      'closedTickets': closedTickets,
    };
  }
}
