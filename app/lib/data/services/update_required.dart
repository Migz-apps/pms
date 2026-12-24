import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The server refuses apps older than the minimum version set in the console
/// (HTTP 426, "app_update_required").
const _upgradeRequired = 426;

/// Whether this app is too old for the server: the app then shows only
/// "Update the app". Changes made offline stay on the phone meanwhile.
final NotifierProvider<UpdateRequired, bool> updateRequiredProvider =
    NotifierProvider<UpdateRequired, bool>(UpdateRequired.new);

class UpdateRequired extends Notifier<bool> {
  @override
  bool build() => false;

  void require() => state = true;

  void clear() => state = false;
}

/// Calls back when the server answers that the app is too old.
class UpdateRequiredInterceptor extends Interceptor {
  const new(this._onUpdateRequired);

  final void Function() _onUpdateRequired;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == _upgradeRequired) _onUpdateRequired();
    handler.next(err);
  }
}
