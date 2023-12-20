import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/widgets/vertical_circle_avatar_card_vertical.dart';

void main() {
  group('VerticalCircleAvatarCard', () {
    testWidgets('should display the correct title',
        (WidgetTester tester) async {
      const String title = 'Test Title';
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VerticalCircleAvatarCard(
              imageURL: 'https://example.com/image.jpg',
              title: Text(title),
              selected: false,
            ),
          ),
        ),
      );

      final Finder titleFinder = find.text(title);
      expect(titleFinder, findsOneWidget);
    });

    testWidgets('should display the correct image',
        (WidgetTester tester) async {
      const String imageURL = 'https://example.com/image.jpg';
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VerticalCircleAvatarCard(
              imageURL: imageURL,
              title: Text('Test Title'),
              selected: false,
            ),
          ),
        ),
      );

      final Finder imageFinder = find.byWidgetPredicate(
        (Widget widget) =>
            widget is CircleAvatar &&
            widget.backgroundImage is CachedNetworkImageProvider,
      );
      expect(imageFinder, findsOneWidget);
    });

    testWidgets('should call onTap when tapped', (WidgetTester tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerticalCircleAvatarCard(
              imageURL: 'https://example.com/image.jpg',
              title: const Text('Test Title'),
              selected: false,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      final Finder cardFinder = find.byType(GestureDetector);
      expect(cardFinder, findsOneWidget);

      await tester.tap(cardFinder);
      await tester.pump();

      expect(tapped, true);
    });
  });
}
