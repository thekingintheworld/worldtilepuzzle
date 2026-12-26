import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/buttons.dart';
import '../controllers/auth_form_controller.dart';
import '../widgets/auth_widgets.dart';

/// M3 Register.
class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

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
                      const AuthLogo(piece: 'លា'),
                      const SizedBox(height: 20),
                      Text(
                        'Create account',
                        style: AppText.headlineLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                      if (c.auth.isGuest) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.goldSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.accent),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.bookmark_added,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Your current guest progress will be saved '
                                  'to your new account.',
                                  style: AppText.bodyMd.copyWith(
                                    color: AppColors.onGoldSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      const TileRow(['ក', 'មូល', 'ឈើ']),
                      const SizedBox(height: 8),
                      const LotusDivider(),
                      const SizedBox(height: 16),
                      AuthField(
                        label: 'Email or phone number',
                        controller: c.contactField,
                        hint: 'e.g. dara@email.com or 012 345 678',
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
                      ),
                      const SizedBox(height: 14),
                      AuthField(
                        label: 'Confirm password',
                        controller: c.confirmField,
                        obscure: !c.showPassword.value,
                        error: c.confirmError.value,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => c.register(),
                      ),
                      const SizedBox(height: 20),
                      PrimaryButton(
                        label: 'Create account',
                        icon: Icons.person_add_alt_1,
                        onPressed: c.register,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: c.openLogin,
                        child: Text(
                          'I already have an account',
                          style: AppText.labelLg.copyWith(
                            color: AppColors.primary,
                          ),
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
