import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/demo_catalog.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/voidify_theme.dart';

Future<void> showCreatePlaylistDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => const _CreatePlaylistDialog(),
  );
}

class _CreatePlaylistDialog extends ConsumerStatefulWidget {
  const _CreatePlaylistDialog();

  @override
  ConsumerState<_CreatePlaylistDialog> createState() =>
      _CreatePlaylistDialogState();
}

class _CreatePlaylistDialogState extends ConsumerState<_CreatePlaylistDialog> {
  final _titleCtrl = TextEditingController();
  final _subtitleCtrl = TextEditingController();
  final Set<String> _pickedIds = {'lunar_pulse'};

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = ref.watch(settingsProvider).accentPreset;
    final accentColor = Color(accent.primaryHex);

    return AlertDialog(
      title: const Text(
        'Новый плейлист',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleCtrl,
                autofocus: true,
                style: const TextStyle(color: VoidifyColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Название плейлиста',
                  hintStyle: const TextStyle(color: VoidifyColors.textTertiary),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.06),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _subtitleCtrl,
                style: const TextStyle(color: VoidifyColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Короткое описание (необязательно)',
                  hintStyle: const TextStyle(color: VoidifyColors.textTertiary),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.06),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Добавить стартовые треки',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: VoidifyColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: DemoCatalog.tracks.map((track) {
                  final selected = _pickedIds.contains(track.id);
                  return FilterChip(
                    selected: selected,
                    label: Text(
                      track.title,
                      style: TextStyle(
                        fontSize: 12,
                        color: selected
                            ? VoidifyColors.amoledBlack
                            : VoidifyColors.textPrimary,
                      ),
                    ),
                    selectedColor: accentColor,
                    backgroundColor: Colors.white.withValues(alpha: 0.07),
                    checkmarkColor: VoidifyColors.amoledBlack,
                    side: BorderSide.none,
                    onSelected: (v) {
                      setState(() {
                        if (v) {
                          _pickedIds.add(track.id);
                        } else {
                          _pickedIds.remove(track.id);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: accentColor,
            foregroundColor: VoidifyColors.amoledBlack,
          ),
          onPressed: () async {
            final name = _titleCtrl.text.trim();
            if (name.isEmpty) return;
            await ref.read(libraryProvider.notifier).createPlaylist(
                  title: name,
                  subtitle: _subtitleCtrl.text.trim(),
                  trackIds: _pickedIds.toList(),
                  primaryHex: accent.primaryHex,
                  secondaryHex: accent.secondaryHex,
                );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Создать'),
        ),
      ],
    );
  }
}
