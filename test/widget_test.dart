import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voidify/main.dart';
import 'package:voidify/screens/profile_settings_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Voidify renders all screens cleanly on a phone viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: VoidifyApp()));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump(const Duration(milliseconds: 250));

    // Branded header & hero content.
    expect(find.text('Voidify'), findsOneWidget);
    expect(find.text('Мой вкус'), findsOneWidget);
    expect(find.textContaining('Ночные оттенки'), findsOneWidget);
    expect(find.text('Для вас'), findsOneWidget);

    // Floating capsule bottom navigation bar.
    expect(find.text('Главная'), findsOneWidget);
    expect(find.text('Медиатека'), findsOneWidget);
    expect(find.text('Поиск'), findsOneWidget);
    expect(find.text('Профиль'), findsOneWidget);

    // Scroll down on Home to verify carousels & offline test tracks.
    final homeScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Открытия'),
      300,
      scrollable: homeScrollable,
    );
    expect(find.text('Открытия'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Недавнее'),
      300,
      scrollable: homeScrollable,
    );
    expect(find.text('Недавнее'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Тестовые треки'),
      300,
      scrollable: homeScrollable,
    );
    expect(find.text('Тестовые треки'), findsOneWidget);

    // Switch to Library tab and verify tabs + pinned cards.
    await tester.tap(find.text('Медиатека'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Любимые'), findsOneWidget);
    expect(find.text('Скачанные'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Плейлисты'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Альбомы'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Исполнители'), findsOneWidget);

    // Switch to Search tab and verify search bar + source switcher menu.
    await tester.tap(find.text('Поиск'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Треки, артисты, жанры…'), findsOneWidget);
    expect(find.text('Локальные'), findsOneWidget);

    await tester.tap(find.text('Локальные'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('YouTube'), findsOneWidget);
    expect(find.text('SoundCloud'), findsOneWidget);
    expect(find.text('Локальные файлы'), findsOneWidget);

    await tester.tap(find.text('YouTube'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.textContaining('Источник YouTube'), findsOneWidget);

    // Switch to Profile/Settings tab and scroll down to verify customization & package info.
    await tester.tap(find.text('Профиль'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Выбрать фото'), findsOneWidget);

    final settingsScrollable = find.descendant(
      of: find.byType(ProfileSettingsScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('com.voidify.player'),
      300,
      scrollable: settingsScrollable,
    );
    expect(find.text('Рукописный шрифт Pacifico'), findsOneWidget);
    expect(find.text('com.voidify.player'), findsOneWidget);

    // Let GoogleFonts finish registering bundled font and flush any relayout frame.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
