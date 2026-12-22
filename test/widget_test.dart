import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recepti_plan/core/widgets/servings_stepper.dart';
import 'package:recepti_plan/core/widgets/state_views.dart';

void main() {
  testWidgets('ServingsStepper menja broj porcija i poštuje granice', (tester) async {
    var value = 1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ServingsStepper(
              value: value,
              min: 1,
              max: 2,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );

    expect(find.text('1 porcija'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('2 porcije'), findsOneWidget);

    // Maksimum je dostignut – dugme + ne menja vrednost.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(value, 2);
  });

  testWidgets('MessageView prikazuje poruku i poziva akciju', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MessageView(
            icon: Icons.favorite_border,
            title: 'Još nema favorita',
            actionLabel: 'Pretraži recepte',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Još nema favorita'), findsOneWidget);
    await tester.tap(find.text('Pretraži recepte'));
    expect(tapped, isTrue);
  });
}
