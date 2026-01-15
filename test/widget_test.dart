import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speed_guarana/app/app.dart';

void main() {
  testWidgets('SpeedGuaraná app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: SpeedGuaranaApp(),
      ),
    );

    // Verify that the app title is displayed
    expect(find.text('SpeedGuaraná'), findsAtLeastNWidgets(1));
    
    // Verify that the icon is displayed
    expect(find.byIcon(Icons.local_drink), findsOneWidget);
    
    // Verify that the button is displayed
    expect(find.text('Começar'), findsOneWidget);
  });
}
