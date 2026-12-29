import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/voidify_theme.dart';

class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final library = ref.watch(libraryProvider);
    final accent = Color(settings.accentPreset.primaryHex);
    final hasCustomBg = settings.customBackgroundPath != null &&
        File(settings.customBackgroundPath!).existsSync();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 178),
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 18),
            child: Text(
              'Профиль',
              style: VoidifyTypography.heading(
                settings,
                fontSize: settings.usePacificoHeadings ? 28 : 26,
              ),
            ),
          ),
        ),

        // Profile summary card.
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: const Color(0xFF0C0C12).withValues(alpha: 0.88),
            border: Border.all(color: VoidifyColors.glassBorder),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          accent,
                          Color(settings.accentPreset.secondaryHex),
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.graphic_eq_rounded,
                      color: VoidifyColors.amoledBlack,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: VoidifyColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'AMOLED · Pacifico ${settings.usePacificoHeadings ? "вкл." : "выкл."}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: VoidifyColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Изменить имя',
                    onPressed: () =>
                        _showRenameDialog(context, ref, settings.displayName),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatBox(value: '${library.totalPlays}', label: 'Запусков'),
                  const SizedBox(width: 10),
                  _StatBox(
                    value: '${library.favoriteIds.length}',
                    label: 'Любимых',
                  ),
                  const SizedBox(width: 10),
                  _StatBox(
                    value: '${library.userPlaylists.length}',
                    label: 'Плейлистов',
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        const _SectionLabel('Фон и AMOLED-оформление'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: const Color(0xFF0C0C12).withValues(alpha: 0.88),
            border: Border.all(color: VoidifyColors.subtleBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: VoidifyColors.amoledBlack,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () async {
                        try {
                          final path = await ref
                              .read(settingsProvider.notifier)
                              .pickCustomBackground();
                          if (path != null && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Фоновое изображение обновлено'),
                              ),
                            );
                          }
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Не удалось открыть галерею на этом устройстве',
                                ),
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.wallpaper_rounded, size: 18),
                      label: const Text(
                        'Выбрать фото',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  if (hasCustomBg ||
                      settings.backdropPreset != BackdropPreset.amoledVoid) ...[
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Сбросить в AMOLED #000000',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        fixedSize: const Size(46, 46),
                      ),
                      onPressed: () => ref
                          .read(settingsProvider.notifier)
                          .clearCustomBackground(),
                      icon: const Icon(Icons.restart_alt_rounded, size: 20),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Встроенные атмосферные фоны',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: VoidifyColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: BackdropPreset.values.map((preset) {
                  final selected =
                      !hasCustomBg && settings.backdropPreset == preset;
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    label: Text(
                      preset.title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? VoidifyColors.amoledBlack
                            : VoidifyColors.textPrimary,
                      ),
                    ),
                    selectedColor: VoidifyColors.textPrimary,
                    backgroundColor: Colors.white.withValues(alpha: 0.06),
                    side: BorderSide(
                      color: selected ? Colors.transparent : VoidifyColors.subtleBorder,
                    ),
                    onSelected: (_) => ref
                        .read(settingsProvider.notifier)
                        .setBackdropPreset(preset),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              _SliderRow(
                label: 'Затемнение фона',
                valueText: '${(settings.backgroundDim * 100).round()}%',
                value: settings.backgroundDim,
                min: 0.1,
                max: 0.92,
                onChanged: (v) =>
                    ref.read(settingsProvider.notifier).setBackgroundDim(v),
              ),
              _SliderRow(
                label: 'Размытие фона',
                valueText: '${settings.backgroundBlur.round()} px',
                value: settings.backgroundBlur,
                min: 0,
                max: 24,
                onChanged: (v) =>
                    ref.read(settingsProvider.notifier).setBackgroundBlur(v),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),
        const _SectionLabel('Акцентный цвет'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: const Color(0xFF0C0C12).withValues(alpha: 0.88),
            border: Border.all(color: VoidifyColors.subtleBorder),
          ),
          child: Row(
            children: AccentPreset.values.map((preset) {
              final swatch = Color(preset.primaryHex);
              final selected = preset == settings.accentPreset;
              return Expanded(
                child: GestureDetector(
                  onTap: () => ref
                      .read(settingsProvider.notifier)
                      .setAccentPreset(preset),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: swatch,
                          border: Border.all(
                            color: selected
                                ? VoidifyColors.textPrimary
                                : Colors.transparent,
                            width: 2.5,
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: swatch.withValues(alpha: 0.5),
                                    blurRadius: 14,
                                  ),
                                ]
                              : null,
                        ),
                        child: selected
                            ? const Icon(
                                Icons.check_rounded,
                                size: 20,
                                color: Colors.black,
                              )
                            : null,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        preset.title.split(' ').first,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          color: selected
                              ? VoidifyColors.textPrimary
                              : VoidifyColors.textSecondary,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 22),
        const _SectionLabel('Типографика · Pacifico'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: const Color(0xFF0C0C12).withValues(alpha: 0.88),
            border: Border.all(color: VoidifyColors.subtleBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Material(
                type: MaterialType.transparency,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: accent,
                  title: const Text(
                    'Рукописный шрифт Pacifico',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: VoidifyColors.textPrimary,
                    ),
                  ),
                  subtitle: const Text(
                    'Применять к заголовкам экранов и плеера',
                    style: TextStyle(
                      fontSize: 12,
                      color: VoidifyColors.textSecondary,
                    ),
                  ),
                  value: settings.usePacificoHeadings,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .setUsePacificoHeadings(v),
                ),
              ),
              const Divider(color: VoidifyColors.subtleBorder, height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.black.withValues(alpha: 0.45),
                  border: Border.all(color: VoidifyColors.subtleBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Voidify · Мой вкус',
                      style: VoidifyTypography.pacifico(
                        fontSize: 22,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Ночные оттенки ваших жанров',
                      style: TextStyle(
                        fontSize: 13,
                        color: VoidifyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),
        const _SectionLabel('О приложении'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: const Color(0xFF0C0C12).withValues(alpha: 0.88),
            border: Border.all(color: VoidifyColors.subtleBorder),
          ),
          child: const Column(
            children: [
              _InfoRow(label: 'Приложение', value: 'Voidify v1.0.0'),
              Divider(color: VoidifyColors.subtleBorder, height: 20),
              _InfoRow(label: 'Package ID', value: 'com.voidify.player'),
              Divider(color: VoidifyColors.subtleBorder, height: 20),
              _InfoRow(label: 'Сборка CI', value: 'GitHub Actions · voidify-release'),
              Divider(color: VoidifyColors.subtleBorder, height: 20),
              _InfoRow(label: 'Аудиодвижок', value: 'just_audio + Riverpod'),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final ctrl = TextEditingController(text: currentName);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Имя слушателя'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: VoidifyColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Введите имя',
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.06),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(settingsProvider.notifier).setDisplayName(ctrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: VoidifyColors.textSecondary,
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white.withValues(alpha: 0.05),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: VoidifyColors.textPrimary,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: VoidifyColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: VoidifyColors.textPrimary,
              ),
            ),
            Text(
              valueText,
              style: const TextStyle(
                fontSize: 12,
                color: VoidifyColors.textSecondary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: VoidifyColors.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: VoidifyColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
