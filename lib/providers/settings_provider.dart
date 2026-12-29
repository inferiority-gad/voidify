import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

const _kBackdropPreset = 'voidify.backdrop_preset';
const _kCustomBgPath = 'voidify.custom_bg_path';
const _kBgDim = 'voidify.bg_dim';
const _kBgBlur = 'voidify.bg_blur';
const _kAccentPreset = 'voidify.accent_preset';
const _kPacificoHeadings = 'voidify.pacifico_headings';
const _kDisplayName = 'voidify.display_name';

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  SharedPreferences? _prefs;

  @override
  AppSettings build() {
    Future.microtask(_loadFromPrefs);
    return const AppSettings();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;

      final presetName = prefs.getString(_kBackdropPreset);
      final accentName = prefs.getString(_kAccentPreset);
      final bgPath = prefs.getString(_kCustomBgPath);
      final validBgPath =
          (bgPath != null && File(bgPath).existsSync()) ? bgPath : null;

      state = AppSettings(
        backdropPreset: BackdropPreset.values.firstWhere(
          (e) => e.name == presetName,
          orElse: () => BackdropPreset.amoledVoid,
        ),
        customBackgroundPath: validBgPath,
        backgroundDim: prefs.getDouble(_kBgDim) ?? 0.62,
        backgroundBlur: prefs.getDouble(_kBgBlur) ?? 8.0,
        accentPreset: AccentPreset.values.firstWhere(
          (e) => e.name == accentName,
          orElse: () => AccentPreset.lunarViolet,
        ),
        usePacificoHeadings: prefs.getBool(_kPacificoHeadings) ?? true,
        displayName: prefs.getString(_kDisplayName) ?? 'Ночной слушатель',
      );
    } catch (_) {
      // Keep default AMOLED settings if storage is unavailable (e.g., tests).
    }
  }

  Future<void> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> setBackdropPreset(BackdropPreset preset) async {
    state = state.copyWith(
      backdropPreset: preset,
      clearCustomBackground: true,
    );
    try {
      await _ensurePrefs();
      await _prefs?.setString(_kBackdropPreset, preset.name);
      await _prefs?.remove(_kCustomBgPath);
    } catch (_) {}
  }

  Future<String?> pickCustomBackground() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2160,
      imageQuality: 88,
    );
    if (picked == null) return null;

    String storedPath = picked.path;
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final ext = picked.path.contains('.') ? picked.path.split('.').last : 'jpg';
      final dest = File(
        '${docsDir.path}/voidify_bg_${DateTime.now().millisecondsSinceEpoch}.$ext',
      );
      await File(picked.path).copy(dest.path);
      storedPath = dest.path;
    } catch (_) {}

    state = state.copyWith(customBackgroundPath: storedPath);
    try {
      await _ensurePrefs();
      await _prefs?.setString(_kCustomBgPath, storedPath);
    } catch (_) {}
    return storedPath;
  }

  Future<void> clearCustomBackground() async {
    state = state.copyWith(
      backdropPreset: BackdropPreset.amoledVoid,
      clearCustomBackground: true,
    );
    try {
      await _ensurePrefs();
      await _prefs?.setString(_kBackdropPreset, BackdropPreset.amoledVoid.name);
      await _prefs?.remove(_kCustomBgPath);
    } catch (_) {}
  }

  Future<void> setBackgroundDim(double value) async {
    final clamped = value.clamp(0.0, 0.92);
    state = state.copyWith(backgroundDim: clamped);
    try {
      await _ensurePrefs();
      await _prefs?.setDouble(_kBgDim, clamped);
    } catch (_) {}
  }

  Future<void> setBackgroundBlur(double value) async {
    final clamped = value.clamp(0.0, 28.0);
    state = state.copyWith(backgroundBlur: clamped);
    try {
      await _ensurePrefs();
      await _prefs?.setDouble(_kBgBlur, clamped);
    } catch (_) {}
  }

  Future<void> setAccentPreset(AccentPreset accent) async {
    state = state.copyWith(accentPreset: accent);
    try {
      await _ensurePrefs();
      await _prefs?.setString(_kAccentPreset, accent.name);
    } catch (_) {}
  }

  Future<void> setUsePacificoHeadings(bool enabled) async {
    state = state.copyWith(usePacificoHeadings: enabled);
    try {
      await _ensurePrefs();
      await _prefs?.setBool(_kPacificoHeadings, enabled);
    } catch (_) {}
  }

  Future<void> setDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    state = state.copyWith(displayName: trimmed);
    try {
      await _ensurePrefs();
      await _prefs?.setString(_kDisplayName, trimmed);
    } catch (_) {}
  }
}
