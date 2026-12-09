import 'package:local_auth/local_auth.dart';

class DeviceAuthenticator {
  DeviceAuthenticator({LocalAuthentication? authentication})
    : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;

  Future<bool> unlock() async {
    final supported = await _authentication.isDeviceSupported();
    if (!supported) {
      throw const DeviceAuthenticationException(
        'This Mac does not have a device password or Touch ID available for this app.',
      );
    }
    return _authentication.authenticate(
      localizedReason: 'Unlock your private Scrap Drawer',
      biometricOnly: false,
      sensitiveTransaction: true,
      persistAcrossBackgrounding: true,
    );
  }
}

class DeviceAuthenticationException implements Exception {
  const DeviceAuthenticationException(this.message);
  final String message;
}
