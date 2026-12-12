/// Response of GET /api/health: { "status": "ok", "database": "connected" }
class HealthStatus {
  const HealthStatus({required this.status, required this.database});

  factory HealthStatus.fromJson(Map<String, dynamic> json) => HealthStatus(
        status: json['status'] as String? ?? 'unknown',
        database: json['database'] as String? ?? 'unknown',
      );

  final String status;
  final String database;

  bool get databaseConnected => database == 'connected';
}
