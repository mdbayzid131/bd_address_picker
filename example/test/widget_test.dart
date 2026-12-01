import 'package:bd_address_picker_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Example app renders BD Address Picker title', (tester) async {
    await tester.pumpWidget(const BdAddressExampleApp());
    expect(find.text('BD Address Picker'), findsOneWidget);
  });
}
