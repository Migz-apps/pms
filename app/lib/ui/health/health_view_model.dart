import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/health_status.dart';
import 'package:pms/data/repositories/health_repository.dart';

/// Current backend status for the System status screen.
final FutureProvider<HealthStatus>
healthStatusProvider = FutureProvider.autoDispose<HealthStatus>(
  (ref) => ref.watch(healthRepositoryProvider).fetch(),
  // The screen offers a manual retry; automatic retries would hide failures.
  retry: (_, _) => null,
);
