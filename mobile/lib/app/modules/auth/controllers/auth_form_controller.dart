import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';
import '../../../service/auth_service.dart';
import '../../../service/progress_service.dart';

/// Checks for the Login / Register fields. Plain functions so they are easy
/// to test. They return the error text, or null if the value is fine.
abstract final class AuthRules {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static const minPassword = 6;

  /// Email, or a phone number: 8–15 digits, spaces / + / - allowed.
  static String? contact(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Enter your email or phone number';
    if (v.contains('@')) {
      return _email.hasMatch(v) ? null : 'This email does not look right';
    }
    if (!RegExp(r'^\+?[\d\s-]+$').hasMatch(v)) {
      return 'Enter an email or a phone number';
    }
    final digits = v.replaceAll(RegExp(r'\D'), '').length;
    return digits >= 8 && digits <= 15
        ? null
        : 'A phone number has 8 to 15 digits';
  }

  static String? password(String value) {
    if (value.isEmpty) return 'Enter your password';
    if (value.length < minPassword) {
      return 'At least $minPassword characters';
    }
    return null;
  }

  static String? confirm(String password, String confirm) {
    if (confirm.isEmpty) return 'Enter your password again';
    return confirm == password ? null : 'Passwords do not match';
  }
}

/// Shared by Login and Register: the fields, show / hide password, errors.
abstract class _AuthFormController extends GetxController {
  _AuthFormController(this.auth);

  final AuthService auth;

  final contactField = TextEditingController();
  final passwordField = TextEditingController();

  final showPassword = false.obs;
  final contactError = RxnString();
  final passwordError = RxnString();

  void togglePassword() => showPassword.toggle();

  String get contact => contactField.text.trim();

  /// Back to where the player came from (e.g. the Vocabulary guest card),
  /// or Home if Login is the first screen.
  void done() {
    final nav = Get.key.currentState;
    if (nav != null && nav.canPop()) {
      // Close Register too if it was opened from Login.
      Get.until(
        (route) =>
            route.settings.name != Routes.login &&
            route.settings.name != Routes.register,
      );
    } else {
      Get.offAllNamed(Routes.home);
    }
  }

  @override
  void onClose() {
    contactField.dispose();
    passwordField.dispose();
    super.onClose();
  }
}

/// M3 Login.
class LoginController extends _AuthFormController {
  LoginController(super.auth);

  /// Returns true if the player is now logged in.
  bool logIn() {
    contactError.value = AuthRules.contact(contactField.text);
    passwordError.value = AuthRules.password(passwordField.text);
    if (contactError.value != null || passwordError.value != null) {
      return false;
    }
    // TODO(SOKET): POST /api/auth/login; show "Wrong password" on 401.
    auth.logIn(contact);
    done();
    return true;
  }

  void playAsGuest() {
    auth.logOut();
    done();
  }

  void openRegister() => Get.offNamed(Routes.register);
}

/// M3 Register. The guest's progress moves into the new account.
class RegisterController extends _AuthFormController {
  RegisterController(super.auth, this._progress);

  final ProgressService _progress;

  final confirmField = TextEditingController();
  final confirmError = RxnString();

  bool register() {
    contactError.value = AuthRules.contact(contactField.text);
    passwordError.value = AuthRules.password(passwordField.text);
    confirmError.value = AuthRules.confirm(
      passwordField.text,
      confirmField.text,
    );
    if (contactError.value != null ||
        passwordError.value != null ||
        confirmError.value != null) {
      return false;
    }
    // TODO(SOKET): POST /api/auth/register, then send the guest progress.
    if (auth.isGuest) _progress.moveGuestTo(contact);
    auth.logIn(contact);
    done();
    return true;
  }

  void openLogin() => Get.offNamed(Routes.login);

  @override
  void onClose() {
    confirmField.dispose();
    super.onClose();
  }
}
