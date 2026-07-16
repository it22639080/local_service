import 'package:fixmate_mobile/app.dart';
import 'package:fixmate_mobile/core/storage/local_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('FixMate app boots', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorageService.init();

    await tester.pumpWidget(const FixMateApp());

    expect(find.text('FixMate'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
  });
}
