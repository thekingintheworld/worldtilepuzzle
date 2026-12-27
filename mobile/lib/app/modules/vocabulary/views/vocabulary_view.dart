import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../game/khmer.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/format.dart';
import '../../../widgets/app_bottom_nav.dart';
import '../../../widgets/buttons.dart';
import '../../../widgets/cards.dart';
import '../controllers/vocabulary_controller.dart';

/// M11 Vocabulary, user and guest versions
/// (docs/design/mobile/m11_vocabulary, m11_vocabulary_guest).
class VocabularyView extends GetView<VocabularyController> {
  const VocabularyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      bottomNavigationBar: const AppBottomNav(current: NavTab.vocabulary),
      body: SafeArea(
        bottom: false,
        child: Obx(
          () => controller.isGuest
              ? _GuestBody(controller: controller)
              : _UserBody(controller: controller),
        ),
      ),
    );
  }
}

class _UserBody extends StatelessWidget {
  const _UserBody({required this.controller});

  final VocabularyController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(() {
            final count = controller.learned.length;
            return _Header(
              learned: count,
              total: controller.total,
              percent: controller.percentOf(count),
            );
          }),
          const SizedBox(height: 12),
          _SearchField(controller: controller.searchField),
          const SizedBox(height: 12),
          Obx(
            () => _FilterChips(
              selected: controller.filter.value,
              onSelected: (f) => controller.filter.value = f,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Obx(() {
              final words = controller.visible(controller.learned);
              if (words.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Text(
                    controller.learned.isEmpty
                        ? 'Match words in a level and they will show up here.'
                        : 'No words match your search.',
                    textAlign: TextAlign.center,
                    style: AppText.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: words.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _WordCard(
                  word: words[i],
                  onFavourite: () =>
                      controller.toggleFavourite(words[i].word.id),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _GuestBody extends StatelessWidget {
  const _GuestBody({required this.controller});

  final VocabularyController controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(learned: 0, total: controller.total, percent: 0),
            const SizedBox(height: 48),
            GuestPromptCard(
              icon: Icons.menu_book_outlined,
              title: 'Log in to build your word collection',
              message:
                  'Words you match in each round are saved here when '
                  'you play with an account.',
              buttons: [
                PrimaryButton(label: 'Log in', onPressed: controller.logIn),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.learned,
    required this.total,
    required this.percent,
  });

  final int learned;
  final int total;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'My Words – $learned of $total',
                style: AppText.headlineLg.copyWith(
                  color: AppColors.onSurface,
                  fontFeatures: AppText.tabular,
                ),
              ),
            ),
            const SizedBox(width: 8),
            learned > 0
                ? Pill.gold(text: '$percent%')
                : Pill(text: '$percent%', border: AppColors.outlineVariant),
          ],
        ),
        const SizedBox(height: 8),
        GoldProgressBar(
          value: total == 0 ? 0 : learned / total,
          label: '$learned of $total words learned',
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      style: AppText.bodyMd.copyWith(color: AppColors.onSurface),
      decoration: InputDecoration(
        hintText: 'Search Khmer or English...',
        hintStyle: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
        prefixIcon: const Icon(
          Icons.search,
          size: 20,
          color: AppColors.onSurfaceVariant,
        ),
        filled: true,
        fillColor: AppColors.surfaceContainerLowest,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        enabledBorder: border(AppColors.outlineVariant),
        focusedBorder: border(AppColors.accent, 2),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final VocabFilter selected;
  final ValueChanged<VocabFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final f in VocabFilter.values)
          Semantics(
            selected: f == selected,
            button: true,
            child: Material(
              color: f == selected
                  ? AppColors.primary
                  : AppColors.surfaceContainerLowest,
              shape: StadiumBorder(
                side: f == selected
                    ? BorderSide.none
                    : const BorderSide(color: AppColors.outlineVariant),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => onSelected(f),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(
                    f.label,
                    style: AppText.labelSm.copyWith(
                      color: f == selected
                          ? AppColors.onPrimary
                          : AppColors.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({required this.word, required this.onFavourite});

  final LearnedWord word;
  final VoidCallback onFavourite;

  @override
  Widget build(BuildContext context) {
    final entry = word.word;
    final favourite = word.progress.favourite;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F3B2A1A),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      children: [
                        Text(
                          entry.word,
                          style: AppText.displayLgMobile.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            entry.roman,
                            style: AppText.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.meaning,
                      style: AppText.titleMd.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onFavourite,
                tooltip: favourite
                    ? 'Remove ${entry.word} from favourites'
                    : 'Add ${entry.word} to favourites',
                icon: Icon(
                  favourite ? Icons.favorite : Icons.favorite_border,
                  color: favourite ? AppColors.primary : AppColors.outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0x99D4C5AE)),
          const SizedBox(height: 8),
          Row(
            children: [
              _MiniTile(text: display(entry.part1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  '+',
                  style: AppText.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              _MiniTile(text: display(entry.part2)),
              const Spacer(),
              Text(
                'matched ${plural(word.progress.timesMatched, 'time')}',
                style: AppText.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontFeatures: AppText.tabular,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small ivory tile showing one word piece.
class _MiniTile extends StatelessWidget {
  const _MiniTile({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.accent),
        boxShadow: const [
          // The thicker bottom edge of a tile.
          BoxShadow(color: AppColors.outlineVariant, offset: Offset(0, 2)),
        ],
      ),
      child: Text(
        text,
        style: AppText.titleMd.copyWith(color: AppColors.onSurface),
      ),
    );
  }
}
