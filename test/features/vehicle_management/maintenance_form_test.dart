import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revix/features/vehicle_management/domain/vehicle.dart';
import 'package:revix/features/vehicle_management/presentation/adaptive_entry_modal.dart';
import 'package:revix/features/vehicle_maintenance/domain/maintenance_record.dart';
import 'package:revix/features/vehicle_maintenance/presentation/maintenance_form_screen.dart';

void main() {
  final vehicle = Vehicle(
    id: 'vehicle-1',
    name: 'Meu Civic',
    brand: 'Honda',
    model: 'Civic',
    yearModel: 2020,
    currentOdometer: 52300,
    fuelType: FuelType.flex,
  );

  testWidgets(
    'opens in a mobile sheet and returns a valid maintenance record',
    (tester) async {
      await _openMaintenanceForm(tester, vehicle: vehicle);

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Registrar ação'), findsOneWidget);
      expect(find.text('Meu Civic · Honda Civic'), findsOneWidget);
      expect(find.text('Quilometragem do serviço (km)'), findsOneWidget);
      await _enterTextVisible(
        tester,
        find.byKey(const ValueKey('maintenance-title-field')),
        'Troca de óleo',
      );
      final odometerField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('maintenance-odometer-field')),
      );
      expect(odometerField.controller?.text, '52.300');
      await tester.tap(find.text('Salvar manutenção'));
      await tester.pumpAndSettle();

      final harness = tester.state<_MaintenanceModalHarnessState>(
        find.byType(_MaintenanceModalHarness),
      );
      expect(harness.result?.title, 'Troca de óleo');
      expect(harness.result?.odometerAtService, 52300);
      expect(harness.result?.vehicleId, 'vehicle-1');
    },
  );

  testWidgets('opens in a desktop dialog and can be canceled', (tester) async {
    await _openMaintenanceForm(
      tester,
      vehicle: vehicle,
      size: const Size(1280, 900),
    );

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    final harness = tester.state<_MaintenanceModalHarnessState>(
      find.byType(_MaintenanceModalHarness),
    );
    expect(harness.didComplete, isTrue);
    expect(harness.result, isNull);
  });

  testWidgets('requires a title before saving', (tester) async {
    await _openMaintenanceForm(tester, vehicle: vehicle);
    await tester.tap(find.text('Salvar manutenção'));
    await tester.pumpAndSettle();

    expect(find.text('Informe um título'), findsOneWidget);
    expect(
      tester
          .state<_MaintenanceModalHarnessState>(
            find.byType(_MaintenanceModalHarness),
          )
          .didComplete,
      isFalse,
    );
  });

  testWidgets('saves a maintenance record when service odometer is blank', (
    tester,
  ) async {
    await _openMaintenanceForm(tester, vehicle: vehicle);
    await _enterTextVisible(
      tester,
      find.byKey(const ValueKey('maintenance-title-field')),
      'Inspeção visual',
    );
    await _enterTextVisible(
      tester,
      find.byKey(const ValueKey('maintenance-odometer-field')),
      '',
    );
    await tester.tap(find.text('Salvar manutenção'));
    await tester.pumpAndSettle();

    final result = tester
        .state<_MaintenanceModalHarnessState>(
          find.byType(_MaintenanceModalHarness),
        )
        .result;
    expect(result?.title, 'Inspeção visual');
    expect(result?.odometerAtService, isNull);
  });

  testWidgets('calculates totals and accepts a direct total', (tester) async {
    await _openMaintenanceForm(tester, vehicle: vehicle);
    await _enterTextVisible(
      tester,
      find.byKey(const ValueKey('maintenance-title-field')),
      'Revisão',
    );
    await _enterTextVisible(
      tester,
      find.byKey(const ValueKey('maintenance-parts-field')),
      '12,50',
    );
    await _enterTextVisible(
      tester,
      find.byKey(const ValueKey('maintenance-labor-field')),
      '7,50',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('maintenance-total-field')),
          )
          .controller
          ?.text,
      '20,00',
    );
    await tester.tap(find.text('Salvar manutenção'));
    await tester.pumpAndSettle();
    var result = tester
        .state<_MaintenanceModalHarnessState>(
          find.byType(_MaintenanceModalHarness),
        )
        .result;
    expect(result?.costPartsCents, 1250);
    expect(result?.costLaborCents, 750);
    expect(result?.totalCostCents, 2000);
    expect(result?.effectiveTotalCostCents, 2000);

    await _openMaintenanceForm(tester, vehicle: vehicle);
    await _enterTextVisible(
      tester,
      find.byKey(const ValueKey('maintenance-title-field')),
      'Reparo',
    );
    await _enterTextVisible(
      tester,
      find.byKey(const ValueKey('maintenance-total-field')),
      '25,00',
    );
    await tester.tap(find.text('Salvar manutenção'));
    await tester.pumpAndSettle();
    result = tester
        .state<_MaintenanceModalHarnessState>(
          find.byType(_MaintenanceModalHarness),
        )
        .result;
    expect(result?.effectiveTotalCostCents, 2500);
  });

  testWidgets('formats the next planned odometer and returns an integer', (
    tester,
  ) async {
    await _openMaintenanceForm(tester, vehicle: vehicle);
    await _enterTextVisible(
      tester,
      find.byKey(const ValueKey('maintenance-title-field')),
      'Revisão',
    );
    await _enterTextVisible(
      tester,
      find.byKey(const ValueKey('maintenance-next-odometer-field')),
      '152300',
    );
    final field = tester.widget<TextFormField>(
      find.byKey(const ValueKey('maintenance-next-odometer-field')),
    );
    expect(field.controller?.text, '152.300');
    await tester.tap(find.text('Salvar manutenção'));
    await tester.pumpAndSettle();
    expect(
      tester
          .state<_MaintenanceModalHarnessState>(
            find.byType(_MaintenanceModalHarness),
          )
          .result
          ?.nextRecommendedOdometer,
      152300,
    );
  });
}

Future<void> _openMaintenanceForm(
  WidgetTester tester, {
  required Vehicle vehicle,
  Size size = const Size(390, 844),
  MaintenanceRecord? initialRecord,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: _MaintenanceModalHarness(
          vehicle: vehicle,
          initialRecord: initialRecord,
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir formulário'));
  await tester.pumpAndSettle();
}

Future<void> _enterTextVisible(
  WidgetTester tester,
  Finder field,
  String value,
) async {
  final scrollable = find.descendant(
    of: find.byType(Form),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(field, 160, scrollable: scrollable.first);
  await tester.enterText(field, value);
}

class _MaintenanceModalHarness extends StatefulWidget {
  const _MaintenanceModalHarness({required this.vehicle, this.initialRecord});

  final Vehicle vehicle;
  final MaintenanceRecord? initialRecord;

  @override
  State<_MaintenanceModalHarness> createState() =>
      _MaintenanceModalHarnessState();
}

class _MaintenanceModalHarnessState extends State<_MaintenanceModalHarness> {
  MaintenanceRecord? result;
  bool didComplete = false;

  Future<void> _openForm() async {
    final saved = await showAdaptiveEntryModal<MaintenanceRecord>(
      context: context,
      builder: (_) => MaintenanceFormScreen(
        vehicle: widget.vehicle,
        initialRecord: widget.initialRecord,
      ),
    );
    if (!mounted) return;
    setState(() {
      result = saved;
      didComplete = true;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: _openForm,
        child: const Text('Abrir formulário'),
      ),
    ),
  );
}
