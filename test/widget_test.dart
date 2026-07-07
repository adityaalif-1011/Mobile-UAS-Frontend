import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:helpdesk_mobile/app.dart';
import 'package:helpdesk_mobile/core/storage/local_storage.dart';

void main() {
  testWidgets('App navigates to login when no token', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorage.init();
    await tester.pumpWidget(const HelpdeskApp());
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
  });
}
