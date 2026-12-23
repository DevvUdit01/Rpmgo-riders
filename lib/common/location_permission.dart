import 'package:geolocator/geolocator.dart';

Future<LocationPermission>? _pendingLocationRequest;

/// One app-wide place that asks for location permission. Several blocs (and
/// several HomeBloc instances) can ask at the same time; the OS allows only
/// one request at once, so everyone waits on the same one.
Future<LocationPermission> ensureLocationPermission() async {
  final permission = await Geolocator.checkPermission();
  if (permission != LocationPermission.denied) return permission;

  final pending = _pendingLocationRequest;
  if (pending != null) return pending;

  final request = Geolocator.requestPermission();
  _pendingLocationRequest = request;
  try {
    return await request;
  } finally {
    if (identical(_pendingLocationRequest, request)) {
      _pendingLocationRequest = null;
    }
  }
}
