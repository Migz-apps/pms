/// State of the backend as reported by `GET /api/v1/health`.
class HealthStatus {
  const new({required this.databaseOk, required this.postgisOk});

  factory fromJson(Map<String, dynamic> json) => HealthStatus(
    databaseOk: json['database'] == 'ok',
    postgisOk: json['postgis'] == true,
  );

  final bool databaseOk;
  final bool postgisOk;
}
