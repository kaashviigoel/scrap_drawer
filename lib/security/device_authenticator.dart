import 'package:local_auth/local_auth.dart';

class DeviceAuthenticator {
  DeviceAuthenticator({LocalAuthentication? authentication})
    : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;

  Future<bool> unlock() async {
    final supported = await _authentication.isDeviceSupported();
    if (!supported) return false;
    return _authentication.authenticate(
      localizedReason: 'Unlock your private Scrap Drawer',
      biometricOnly: false,
      sensitiveTransaction: true,
      persistAcrossBackgrounding: true,
    );
  }
}
