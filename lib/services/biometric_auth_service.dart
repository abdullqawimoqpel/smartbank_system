import 'package:local_auth/local_auth.dart';
import '../core/error/result.dart';

class BiometricAuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<Result<bool>> isBiometricsAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
      return Success(canAuthenticate);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  Future<Result<bool>> authenticate() async {
    try {
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: 'Please authenticate to proceed',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      return Success(didAuthenticate);
    } catch (e) {
      return Failure(e.toString());
    }
  }
}
