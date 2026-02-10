// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:crop_mobile_app/main.dart';
import 'package:crop_mobile_app/providers/locale_provider.dart';
import 'package:crop_mobile_app/providers/motion_provider.dart';
import 'package:crop_mobile_app/providers/theme_provider.dart';
import 'package:crop_mobile_app/providers/user_provider.dart';

void main() {
  testWidgets('App boots and shows a welcome screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider(create: (_) => MotionProvider()),
        ],
        child: const CropApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(Scaffold), findsWidgets);
  });
}
