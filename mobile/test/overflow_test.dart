import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nomad_lux/app/data/models/booking.dart';
import 'package:nomad_lux/app/data/models/misc_models.dart';
import 'package:nomad_lux/app/data/models/property.dart';
import 'package:nomad_lux/app/modules/create/widgets/create_parts.dart';
import 'package:nomad_lux/app/modules/home/widgets/feed_post.dart';
import 'package:nomad_lux/app/modules/property/widgets/property_sections.dart';
import 'package:nomad_lux/app/modules/trips/widgets/booking_tiles.dart';
import 'package:nomad_lux/app/widgets/ig_button.dart';
import 'package:nomad_lux/app/widgets/post/post_footer.dart';
import 'package:nomad_lux/app/widgets/post/post_header.dart';
import 'package:nomad_lux/app/widgets/property_list_tile.dart';
import 'package:nomad_lux/app/widgets/state_views.dart';

/// Renders widgets on a narrow phone with large text: any RenderFlex overflow fails the test.
const _long = 'An extremely long listing title that keeps going and going to test ellipsis handling everywhere';

final _property = Property.fromJson({
  'id': 'p1',
  'host_id': 'h1',
  'title': _long,
  'description': '$_long $_long',
  'price': 1234567.89,
  'currency': 'XOF',
  'location': {'city': 'Ouagadougou-Centre-Ville-Très-Long', 'country': 'Burkina Faso'},
  'images': <String>[],
  'property_type': 'guest_house',
  'max_guests': 16,
  'bedrooms': 12,
  'bathrooms': 10,
  'amenities': ['air_conditioning', 'very_long_amenity_name_for_layout_testing'],
  'review_count': 1234,
  'rating': 4.87,
  'like_count': 98765,
  'created_at': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
  'host': {'id': 'h1', 'display_name': 'Maximilian Alexander Konstantinopoulos Smith', 'is_identity_verified': true},
});

Booking _booking(String status) => Booking.fromJson({
      'id': 'b1',
      'property_id': 'p1',
      'guest_id': 'g1',
      'host_id': 'h1',
      'check_in_date': '2026-12-24',
      'check_out_date': '2027-01-02',
      'guest_count': 12,
      'total_amount': 98765432.1,
      'currency': 'XOF',
      'status': status,
      'created_at': DateTime.now().toIso8601String(),
      'property': {'title': _long, 'images': <String>[], 'location': {'city': 'Cotonou'}},
      'guest': {'display_name': 'Maximilian Alexander Konstantinopoulos Smith'},
    });

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(320, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(size: Size(320, 900), textScaler: TextScaler.linear(1.3)),
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('post header, caption, book bar, actions', (t) async {
    await _pump(
      t,
      Column(children: [
        PostHeader(property: _property, actions: [PostMenuAction('Share', FontAwesomeIcons.paperPlane, () {})]),
        PostBookBar(property: _property, onTap: () {}),
        PostActions(liked: true, onLike: () {}, onComment: () {}, onShare: () {}),
        PostCaption(property: _property, likes: 98765, onReviews: () {}),
      ]),
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('trip and request tiles for every status', (t) async {
    await _pump(
      t,
      Column(children: [
        for (final s in BookingStatus.values) ...[
          TripTile(booking: _booking(s.value), busy: false, onOpen: () {}, onPay: () {}, onCancel: () {}),
          RequestTile(booking: _booking(s.value), busy: false, onOpen: () {}, onAccept: () {}, onDecline: () {}),
        ],
      ]),
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('detail sections, list tile, review, stepper, empty state, buttons', (t) async {
    await _pump(
      t,
      Column(children: [
        PropertyStats(property: _property),
        AmenitiesWrap(amenities: _property.amenities),
        HostCard(host: _property.host),
        ReviewTile(review: Review(id: 'r', rating: 5, text: _long, reviewerName: 'Maximilian Alexander', createdAt: DateTime.now())),
        PropertyListTile(property: _property, onTap: () {}),
        StepperRow(label: 'Bathrooms and powder rooms', value: 10, onChanged: (_) {}),
        const SizedBox(height: 300, child: EmptyState(icon: FontAwesomeIcons.house, title: 'No stays yet', subtitle: _long)),
        Row(children: const [Expanded(child: IgButton.secondary(_long)), SizedBox(width: 8), Expanded(child: IgButton('Accept'))]),
      ]),
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('feed skeleton', (t) async {
    await _pump(t, const FeedPostShimmer());
    expect(t.takeException(), isNull);
  });
}
