import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab4/add_outfit_sheet.dart';
import 'package:lab4/aesthetic_screen.dart';
import 'package:lab4/auth_screen.dart';
import 'package:lab4/models.dart';
import 'package:lab4/outfit_view_page.dart';
import 'package:lab4/theme.dart';

void main() {
  const sizes = {
    'phone': Size(412, 915),
    'desktop': Size(1280, 800),
  };

  final user = User(1, 'demo@test.com', 'rock_punk');

  Future<void> showScreen(
      WidgetTester tester,
      Size size,
      Widget screen,
      ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: appTheme(AppColors.brand), home: screen),
    );
    await tester.pumpAndSettle();
  }

  for (final entry in sizes.entries) {
    testWidgets('Login screen fits on ${entry.key}', (tester) async {
      await showScreen(tester, entry.value, AuthScreen(onLogin: (_) {}));

      expect(find.text('Log in'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Aesthetic picker fits on ${entry.key}', (tester) async {
      await showScreen(
        tester,
        entry.value,
        AestheticPickerScreen(
          user: user,
          onSaved: (_) {},
          onLogout: () {},
          onCancel: () {},
        ),
      );

      expect(find.text('Save my aesthetic'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('New outfit sheet fits on ${entry.key}', (tester) async {
      await showScreen(
        tester,
        entry.value,
        Scaffold(
          body: AddOutfitSheet(user: user, category: 'rock_punk'),
        ),
      );

      expect(find.text('Save outfit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Outfit viewer fits on ${entry.key}', (tester) async {
      final outfit = Outfit(
        id: 1,
        userId: user.id,
        category: 'rock_punk',
        title: 'Test outfit',
        notes: 'A jacket and boots',
        image: _tinyPng,
        createdAt: '2026-11-27T15:39:00.000',
      );

      await showScreen(tester, entry.value, OutfitViewPage(outfit: outfit));

      expect(find.text('Test outfit'), findsOneWidget);
      expect(find.textContaining('27 NOV 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

final _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);