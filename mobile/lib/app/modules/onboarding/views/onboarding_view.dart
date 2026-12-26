import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/buttons.dart';
import '../../../widgets/cards.dart';
import '../../auth/widgets/auth_widgets.dart';
import '../controllers/onboarding_controller.dart';

/// M2 How to Play (3 slides).
class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: KbachFrame(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      const SizedBox(width: 32),
                      Expanded(
                        child: Text(
                          'How to Play',
                          textAlign: TextAlign.center,
                          style: AppText.labelLg.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Obx(
                        () => c.isLast
                            ? const SizedBox(width: 56)
                            : TextButton(
                                onPressed: c.finish,
                                child: Text(
                                  'Skip',
                                  style: AppText.labelLg.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: c.pages,
                    onPageChanged: c.onPageChanged,
                    children: const [
                      _Slide(
                        picture: _MatchPicture(),
                        title: 'Match pieces to make Khmer words',
                        text:
                            'Tap two tiles that join into a real Khmer word. '
                            'Matched words are saved straight to your '
                            'vocabulary.',
                      ),
                      _Slide(
                        picture: _OpenPicture(),
                        title: 'Only open tiles can be picked',
                        text:
                            'A tile is open when nothing sits on top and at '
                            'least its left or right side is free.',
                      ),
                      _Slide(
                        picture: _StarsPicture(),
                        title: 'Learn words, earn stars',
                        text:
                            'Chain quick matches for combo multipliers, '
                            'complete level missions, and unlock advanced '
                            'Khmer topics.',
                      ),
                    ],
                  ),
                ),
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < OnboardingController.slides; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == c.page.value ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == c.page.value
                                ? AppColors.primary
                                : AppColors.outlineVariant,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Obx(
                  () => PrimaryButton(
                    label: c.isLast ? 'Start Playing' : 'Next',
                    icon: c.isLast ? Icons.play_arrow : Icons.arrow_forward,
                    onPressed: c.next,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.picture,
    required this.title,
    required this.text,
  });

  final Widget picture;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      children: [
        const SizedBox(height: 16),
        SizedBox(height: 280, child: Center(child: picture)),
        const SizedBox(height: 24),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppText.headlineLg.copyWith(color: AppColors.onSurface),
        ),
        const SizedBox(height: 10),
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
        ),
      ],
    ),
  );
}

/// Slide 1: សា + លា → សាលា "school".
class _MatchPicture extends StatelessWidget {
  const _MatchPicture();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PictureTile('សា', width: 64),
          SizedBox(width: 16),
          PictureTile('លា', width: 64),
        ],
      ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Icon(Icons.arrow_downward, color: AppColors.accent, size: 28),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.success, width: 2),
        ),
        child: Column(
          children: [
            Text(
              'សាលា',
              style: AppText.displayLgMobile.copyWith(color: AppColors.primary),
            ),
            Text(
              'saa-laa',
              style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            const Pill(
              text: 'school',
              background: AppColors.successContainer,
              foreground: AppColors.onSuccessContainer,
            ),
          ],
        ),
      ),
    ],
  );
}

/// Slide 2: an open tile on top of a locked one, and a row.
class _OpenPicture extends StatelessWidget {
  const _OpenPicture();

  Widget _badge(String text, bool open) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: open ? AppColors.successContainer : AppColors.lockedSurface,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: open ? AppColors.success : AppColors.outline),
    ),
    child: Text(
      text,
      style: AppText.labelSm.copyWith(
        color: open ? AppColors.onSuccessContainer : AppColors.onLockedSurface,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      SizedBox(
        width: 100,
        height: 160,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              left: 18,
              top: 40,
              child: PictureTile('ប្រ', width: 64, locked: true),
            ),
            const Positioned(
              left: 8,
              top: 24,
              child: PictureTile('មូល', width: 64),
            ),
            Positioned(left: 0, top: 0, child: _badge('Open', true)),
            Positioned(right: 0, bottom: 0, child: _badge('Locked', false)),
          ],
        ),
      ),
      const SizedBox(width: 24),
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PictureTile('ផ្លែ', width: 52, locked: true),
              SizedBox(width: 4),
              PictureTile('ឈើ', width: 52),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Right side free',
            style: AppText.labelSm.copyWith(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    ],
  );
}

/// Slide 3: stars, My Words, combo.
class _StarsPicture extends StatelessWidget {
  const _StarsPicture();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(Icons.star_rounded, size: 52, color: AppColors.accent),
          Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Icon(Icons.star_rounded, size: 68, color: AppColors.accent),
          ),
          Icon(Icons.star_rounded, size: 52, color: AppColors.accent),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accent, width: 2),
            ),
            child: Row(
              children: [
                const Icon(Icons.menu_book, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'My Words',
                  style: AppText.titleMd.copyWith(color: AppColors.onSurface),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              const Pill.gold(
                text: 'x3',
                icon: Icons.local_fire_department,
                iconColor: AppColors.primary,
              ),
              const SizedBox(height: 4),
              Text(
                'Combo bonus',
                style: AppText.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
