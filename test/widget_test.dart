import 'package:flutter_test/flutter_test.dart';
import 'package:wisam_instagram_downloader/main.dart';

void main() {
  testWidgets('shows the WISAM downloader home screen', (tester) async {
    await tester.pumpWidget(const WisamDownloaderApp());
    expect(find.text('WISAM INSTAGRAM'), findsOneWidget);
    expect(find.text('رابط Instagram'), findsOneWidget);
  });
}
