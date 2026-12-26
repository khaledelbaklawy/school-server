import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasd_control/main.dart';

void main() {
  testWidgets('Login screen renders in Arabic RTL, toggles dark/light mode, and signs in', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RasdControlApp());
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('الوضع الداكن'), findsOneWidget);

    // Toggle to Dark mode
    await tester.tap(find.text('الوضع الداكن'));
    await tester.pumpAndSettle();
    expect(find.text('وضع النهار'), findsOneWidget);

    // Toggle back to Light mode
    await tester.tap(find.text('وضع النهار'));
    await tester.pumpAndSettle();
    expect(find.text('الوضع الداكن'), findsOneWidget);

    // Sign in with default prefilled admin account
    await tester.tap(find.text('دخول إلى النظام'));
    await tester.pumpAndSettle();

    expect(find.text('نظرة عامة على الكنترول'), findsOneWidget);
    expect(find.text('لوحة التحكم'), findsWidgets);
  });
}
