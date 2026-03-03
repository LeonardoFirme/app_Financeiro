// test/widget_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:app_finance/main.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  testWidgets('Teste de carregamento inicial do AppFinance', (WidgetTester tester) async {

    await tester.pumpWidget(const AppFinance());

    expect(find.text('Minhas Despesas'), findsOneWidget);
  });
}