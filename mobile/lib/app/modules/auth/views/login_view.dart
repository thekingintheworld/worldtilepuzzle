import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/buttons.dart';
import '../controllers/auth_form_controller.dart';
import '../widgets/auth_widgets.dart';

/// M3 Login.
class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: KbachFrame(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Obx(
                  () => Column(
                    children: [
                      const AuthLogo(piece: 'សា'),
                      const SizedBox(height: 20),
                      Text(
                        'Welcome back',
                        style: AppText.headlineLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const TileRow(['ប្រ', 'សា', 'លា']),
                      const SizedBox(height: 8),
                      const LotusDivider(),
                      const SizedBox(height: 16),
                      AuthField(
                        label: 'Email or phone number',
                        controller: c.contactField,
                        hint: 'e.g. sokha@email.com or 012 345 678',
                        keyboardType: TextInputType.emailAddress,
                        error: c.contactError.value,
                      ),
                      const SizedBox(height: 14),
                      AuthField(
                        label: 'Password',
                        controller: c.passwordField,
                        obscure: !c.showPassword.value,
                        onToggleObscure: c.togglePassword,
                        error: c.passwordError.value,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => c.logIn(),
                      ),
                      const SizedBox(height: 20),
                      PrimaryButton(
                        label: 'Log in',
                        icon: Icons.login,
                        onPressed: c.logIn,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: c.openRegister,
                        child: Text(
                          'Create an account',
                          style: AppText.labelLg.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const OrDivider(),
                      const SizedBox(height: 16),
                      SecondaryButton(
                        label: 'Play as guest',
                        icon: Icons.person_outline,
                        onPressed: c.playAsGuest,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Guest progress is saved on this phone only',
                        style: AppText.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
