import 'json_read.dart';

/// "Story" on the home screen: a popular city.
class PopularPlace {
  final String id;
  final String name;
  final String country;
  final int propertyCount;
  final String? image;
  const PopularPlace({required this.id, required this.name, required this.country, required this.propertyCount, this.image});

  factory PopularPlace.fromJson(Map<String, dynamic> j) => PopularPlace(
        id: JsonRead.str(j['id']),
        name: JsonRead.str(j['name']),
        country: JsonRead.str(j['country']),
        propertyCount: JsonRead.integer(j['property_count']),
        image: JsonRead.strOrNull(j['featured_image']),
      );
}

class FeedPage<T> {
  final List<T> items;
  final bool hasNext;
  final int total;
  const FeedPage(this.items, {this.hasNext = false, this.total = 0});
}

class Review {
  final String id;
  final int rating;
  final String text;
  final String reviewerName;
  final String? reviewerAvatar;
  final DateTime? createdAt;
  const Review({required this.id, required this.rating, required this.text, required this.reviewerName, this.reviewerAvatar, this.createdAt});

  factory Review.fromJson(Map<String, dynamic> j) {
    final r = JsonRead.map(j['reviewer']);
    return Review(
      id: JsonRead.str(j['id']),
      rating: JsonRead.integer(j['rating']),
      text: JsonRead.str(j['review_text']),
      reviewerName: JsonRead.str(r['display_name'], 'Guest'),
      reviewerAvatar: JsonRead.strOrNull(r['avatar_url']),
      createdAt: JsonRead.date(j['created_at']),
    );
  }
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime? createdAt;
  const AppNotification({required this.id, required this.title, required this.message, required this.type, required this.isRead, this.createdAt});

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: JsonRead.str(j['id']),
        title: JsonRead.str(j['title']),
        message: JsonRead.str(j['message']),
        type: JsonRead.str(j['type']),
        isRead: JsonRead.boolean(j['is_read']),
        createdAt: JsonRead.date(j['created_at']),
      );

  AppNotification markRead() => AppNotification(id: id, title: title, message: message, type: type, isRead: true, createdAt: createdAt);
}

class Wallet {
  final String currency;
  final double totalBalance;
  final double pendingAmount;
  final double payoutBalance;
  final double successfulAmount;
  final DateTime? nextPayoutAllowedAt;
  const Wallet({
    this.currency = 'XOF',
    this.totalBalance = 0,
    this.pendingAmount = 0,
    this.payoutBalance = 0,
    this.successfulAmount = 0,
    this.nextPayoutAllowedAt,
  });

  factory Wallet.fromJson(Map<String, dynamic> j) => Wallet(
        currency: JsonRead.str(j['currency'], 'XOF'),
        totalBalance: JsonRead.number(j['total_balance']),
        pendingAmount: JsonRead.number(j['pending_amount']),
        payoutBalance: JsonRead.number(j['payout_balance']),
        successfulAmount: JsonRead.number(j['successful_amount']),
        nextPayoutAllowedAt: JsonRead.date(j['next_payout_allowed_at']),
      );
}

/// A Gloswitch payment method offered by the server (`gloswitch-payments`, action `methods`).
class PaymentMethodOption {
  final String code;
  final String label;
  final String country;
  final String countryName;
  final String? logo;
  final bool isCard;
  const PaymentMethodOption({required this.code, required this.label, required this.country, required this.countryName, this.logo, required this.isCard});

  factory PaymentMethodOption.fromJson(Map<String, dynamic> j) => PaymentMethodOption(
        code: JsonRead.str(j['code']),
        label: JsonRead.str(j['label']),
        country: JsonRead.str(j['country']),
        countryName: JsonRead.str(j['country_name']),
        logo: JsonRead.strOrNull(j['logo']),
        isCard: JsonRead.str(j['type']) == 'card',
      );
}
