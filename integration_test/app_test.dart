import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_application_1/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full app flow', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 4));

    // --- SCREEN 1: Home ---
    print('[HOME] text on screen: ${_texts(tester)}');
    expect(find.text('Note Taker'), findsOneWidget);
    await binding.takeScreenshot('01_home');
    print('[HOME] PASS');

    // Navigate to Notes (second InkWell)
    final btns = find.byType(InkWell);
    print('[HOME] InkWell count: ${btns.evaluate().length}');
    await tester.tap(btns.last);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    print('[NOTES_LIST] text on screen: ${_texts(tester)}');
    await binding.takeScreenshot('02_notes_list');

    // What state are we in?
    final hasEmpty = find.text('No notes yet').evaluate().isNotEmpty;
    final hasError = find.textContaining('Failed').evaluate().isNotEmpty;
    final hasLoading = find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
    print('[NOTES_LIST] empty=$hasEmpty error=$hasError loading=$hasLoading');

    if (hasError) {
      final errWidgets = find.textContaining('Failed').evaluate();
      print('[ERROR] ${(errWidgets.first.widget as Text).data}');
    }

    // Only continue if no error
    expect(hasError, false, reason: 'Notes list showed error');
    expect(find.text('Notes'), findsOneWidget);

    if (hasEmpty) {
      // --- Create note ---
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await binding.takeScreenshot('03_add_dialog');

      // Fill title
      final titleField = find.widgetWithText(TextField, 'Title');
      final contentField = find.widgetWithText(TextField, 'Content');
      await tester.tap(titleField);
      await tester.pumpAndSettle();
      await tester.enterText(titleField, 'Test Note');
      await tester.pumpAndSettle();

      await tester.tap(contentField);
      await tester.pumpAndSettle();
      await tester.enterText(contentField, 'Hello world content');
      await tester.pumpAndSettle();
      await binding.takeScreenshot('04_add_dialog_filled');

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle(const Duration(seconds: 4));
      print('[NOTES_LIST after save] text: ${_texts(tester)}');
      await binding.takeScreenshot('05_notes_list_after_save');
    }

    // Tap first note
    final noteTiles = find.byType(ListTile);
    print('[NOTES_LIST] ListTile count: ${noteTiles.evaluate().length}');
    if (noteTiles.evaluate().isNotEmpty) {
      await tester.tap(noteTiles.first);
      await tester.pumpAndSettle(const Duration(seconds: 3));
      print('[NOTE_DETAIL] text: ${_texts(tester)}');
      await binding.takeScreenshot('06_note_detail');

      // Back
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
    }

    // Back to home
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('07_home_again');

    // --- CAMERA VIEW ---
    final btns2 = find.byType(InkWell);
    await tester.tap(btns2.first);  // camera = first button
    await tester.pumpAndSettle(const Duration(seconds: 4));
    print('[CAMERA] text: ${_texts(tester)}');
    await binding.takeScreenshot('08_camera');

    final camEmpty = find.text('No photos yet').evaluate().isNotEmpty;
    final camError = find.textContaining('Failed').evaluate().isNotEmpty;
    print('[CAMERA] empty=$camEmpty error=$camError');
  });
}

List<String> _texts(WidgetTester t) =>
    find.byType(Text).evaluate()
        .map((e) => (e.widget as Text).data ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
