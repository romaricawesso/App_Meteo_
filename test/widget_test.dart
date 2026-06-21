import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:meteo_app/main.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  testWidgets('affiche l’état initial et le formulaire de recherche', (
    tester,
  ) async {
    await tester.pumpWidget(const MeteoApp());
    await tester.pumpAndSettle();

    expect(find.text('Application Météo'), findsOneWidget);
    expect(find.text('Recherchez une ville'), findsOneWidget);
    expect(find.text('Obtenir la météo'), findsOneWidget);
  });
}
