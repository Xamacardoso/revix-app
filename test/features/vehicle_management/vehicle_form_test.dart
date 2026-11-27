import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revix/features/vehicle_management/domain/vehicle.dart';
import 'package:revix/features/vehicle_management/presentation/adaptive_entry_modal.dart';
import 'package:revix/features/vehicle_management/presentation/brazilian_odometer.dart';
import 'package:revix/features/vehicle_management/presentation/brazilian_plate.dart';
import 'package:revix/features/vehicle_management/presentation/vehicle_form_screen.dart';

void main() {
  group('Brazilian plate formatting and validation', () {
    test('formats old plate pattern with a hyphen', () {
      expect(formatBrazilianPlate('abc1234'), 'ABC-1234');
      expect(isBrazilianPlateValid('ABC-1234'), isTrue);
    });

    test('keeps Mercosul plate pattern without a hyphen', () {
      expect(formatBrazilianPlate('abc1d23'), 'ABC1D23');
      expect(isBrazilianPlateValid('ABC1D23'), isTrue);
    });

    test('allows an empty optional plate and rejects invalid values', () {
      expect(isBrazilianPlateValid(''), isTrue);
      expect(isBrazilianPlateValid('AB-123'), isFalse);
      expect(isBrazilianPlateValid('ABC12D3'), isFalse);
    });
  });

  group('Brazilian odometer formatting', () {
    final formatter = BrazilianOdometerInputFormatter();

    test('groups thousands and keeps the caret at the digit position', () {
      final formatted = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '52300',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );
      expect(formatted.text, '52.300');
      expect(formatted.selection.baseOffset, 6);
      expect(parseBrazilianOdometer(formatted.text), 52300);

      final edited = formatter.formatEditUpdate(
        formatted,
        const TextEditingValue(
          text: '529.300',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      expect(edited.text, '529.300');
      expect(edited.selection.baseOffset, 3);
      expect(parseBrazilianOdometer(edited.text), 529300);
    });

    test('handles values shorter than one thousand and empty input', () {
      expect(formatBrazilianOdometer('523'), '523');
      expect(formatBrazilianOdometer(''), '');
      expect(parseBrazilianOdometer(''), isNull);
    });
  });

  testWidgets('opens as a mobile sheet and can be canceled without a result', (
    tester,
  ) async {
    await _openVehicleForm(tester, size: const Size(390, 844));

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Novo veículo'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    final harness = tester.state<_VehicleModalHarnessState>(
      find.byType(_VehicleModalHarness),
    );
    expect(harness.didComplete, isTrue);
    expect(harness.result, isNull);
  });

  testWidgets('opens as a centered desktop dialog', (tester) async {
    await _openVehicleForm(tester, size: const Size(1280, 900));

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
  });

  testWidgets('shows inline errors for missing required fields', (
    tester,
  ) async {
    await _openVehicleForm(tester, size: const Size(390, 844));
    await tester.tap(find.text('Salvar veículo'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o apelido'), findsOneWidget);
    expect(
      tester
          .state<_VehicleModalHarnessState>(find.byType(_VehicleModalHarness))
          .didComplete,
      isFalse,
    );
  });

  testWidgets('formats typed odometer and returns an integer on save', (
    tester,
  ) async {
    await _openVehicleForm(tester, size: const Size(390, 844));
    await _fillRequiredVehicleFields(tester);
    await _enterTextVisible(
      tester,
      find.byKey(const ValueKey('vehicle-odometer-field')),
      '52300',
    );

    final odometerField = tester.widget<TextFormField>(
      find.byKey(const ValueKey('vehicle-odometer-field')),
    );
    expect(odometerField.controller?.text, '52.300');
    await tester.tap(find.text('Salvar veículo'));
    await tester.pumpAndSettle();

    final harness = tester.state<_VehicleModalHarnessState>(
      find.byType(_VehicleModalHarness),
    );
    expect(harness.result?.currentOdometer, 52300);
  });

  testWidgets(
    'rejects future manufacture and model years, accepts current year',
    (tester) async {
      final currentYear = DateTime.now().year;
      await _openVehicleForm(tester, size: const Size(390, 844));
      await _fillRequiredVehicleFields(tester);
      await _enterTextVisible(
        tester,
        find.byKey(const ValueKey('vehicle-model-year-field')),
        '${currentYear + 1}',
      );
      await tester.tap(find.text('Salvar veículo'));
      await tester.pumpAndSettle();
      expect(
        find.text('O ano não pode ser posterior ao vigente ($currentYear)'),
        findsOneWidget,
      );

      await _enterTextVisible(
        tester,
        find.byKey(const ValueKey('vehicle-model-year-field')),
        '$currentYear',
      );
      await _enterTextVisible(
        tester,
        find.byKey(const ValueKey('vehicle-manufacture-year-field')),
        '${currentYear + 1}',
      );
      await tester.tap(find.text('Salvar veículo'));
      await tester.pumpAndSettle();
      expect(
        find.text('O ano não pode ser posterior ao vigente ($currentYear)'),
        findsOneWidget,
      );

      await _enterTextVisible(
        tester,
        find.byKey(const ValueKey('vehicle-manufacture-year-field')),
        '$currentYear',
      );
      await tester.tap(find.text('Salvar veículo'));
      await tester.pumpAndSettle();
      final harness = tester.state<_VehicleModalHarnessState>(
        find.byType(_VehicleModalHarness),
      );
      expect(harness.result?.yearModel, currentYear);
      expect(harness.result?.yearManufacture, currentYear);
    },
  );

  testWidgets('edits and offers all supported vehicle categories', (
    tester,
  ) async {
    final motorcycle = Vehicle(
      id: 'motorcycle-form',
      name: 'Minha moto',
      brand: 'Honda',
      model: 'CB 500X',
      yearModel: 2023,
      currentOdometer: 12000,
      fuelType: FuelType.gasoline,
      vehicleType: VehicleType.motorcycle,
    );
    await _openVehicleForm(
      tester,
      size: const Size(1280, 900),
      initialVehicle: motorcycle,
    );

    await _scrollUntilVisible(
      tester,
      find.byKey(const ValueKey('vehicle-type-field')),
    );
    final typeField = tester.widget<DropdownButtonFormField<VehicleType>>(
      find.byKey(const ValueKey('vehicle-type-field')),
    );
    expect(typeField.initialValue, VehicleType.motorcycle);
    await tester.tap(find.byKey(const ValueKey('vehicle-type-field')));
    await tester.pumpAndSettle();
    expect(find.text('Carro'), findsOneWidget);
    expect(find.text('Motocicleta'), findsWidgets);
    expect(find.text('Caminhão'), findsOneWidget);
    expect(find.text('Van'), findsOneWidget);
    expect(find.text('Ônibus'), findsOneWidget);
    expect(find.text('Outro veículo'), findsOneWidget);
    await tester.tap(find.text('Caminhão'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();

    expect(
      tester
          .state<_VehicleModalHarnessState>(find.byType(_VehicleModalHarness))
          .result
          ?.vehicleType,
      VehicleType.truck,
    );
  });
}

Future<void> _openVehicleForm(
  WidgetTester tester, {
  required Size size,
  Vehicle? initialVehicle,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: _VehicleModalHarness(initialVehicle: initialVehicle),
      ),
    ),
  );
  await tester.tap(find.text('Abrir formulário'));
  await tester.pumpAndSettle();
}

Future<void> _fillRequiredVehicleFields(WidgetTester tester) async {
  await _enterTextVisible(
    tester,
    find.byKey(const ValueKey('vehicle-name-field')),
    'Meu veículo',
  );
  await _enterTextVisible(
    tester,
    find.byKey(const ValueKey('vehicle-brand-field')),
    'Honda',
  );
  await _enterTextVisible(
    tester,
    find.byKey(const ValueKey('vehicle-model-field')),
    'Civic',
  );
  await _enterTextVisible(
    tester,
    find.byKey(const ValueKey('vehicle-model-year-field')),
    '${DateTime.now().year}',
  );
  await _enterTextVisible(
    tester,
    find.byKey(const ValueKey('vehicle-odometer-field')),
    '52300',
  );
}

Future<void> _enterTextVisible(
  WidgetTester tester,
  Finder field,
  String value,
) async {
  await _scrollUntilVisible(tester, field);
  await tester.enterText(field, value);
}

Future<void> _scrollUntilVisible(WidgetTester tester, Finder target) async {
  final scrollable = find.descendant(
    of: find.byType(Form),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(target, 160, scrollable: scrollable.first);
}

class _VehicleModalHarness extends StatefulWidget {
  const _VehicleModalHarness({this.initialVehicle});

  final Vehicle? initialVehicle;

  @override
  State<_VehicleModalHarness> createState() => _VehicleModalHarnessState();
}

class _VehicleModalHarnessState extends State<_VehicleModalHarness> {
  Vehicle? result;
  bool didComplete = false;

  Future<void> _openForm() async {
    final saved = await showAdaptiveEntryModal<Vehicle>(
      context: context,
      builder: (_) => VehicleFormScreen(initialVehicle: widget.initialVehicle),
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
