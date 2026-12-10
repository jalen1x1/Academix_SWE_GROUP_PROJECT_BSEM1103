import 'package:local_auth/local_auth.dart';

class BiometricUnlockService {
  BiometricUnlockService([LocalAuthentication? authentication])
      : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;

  Future<bool> isAvailable() async {
    final canCheck = await _authentication.canCheckBiometrics;
    final deviceSupported = await _authentication.isDeviceSupported();
    return canCheck || deviceSupported;
  }

  Future<bool> unlock() async {
    if (!await isAvailable()) return false;

    return _authentication.authenticate(
      localizedReason: 'Unlock your existing EduTrack session',
      persistAcrossBackgrounding: false,
    );
  }
}
