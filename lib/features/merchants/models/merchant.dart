import 'merchant.dart';

export '../../../core/models/merchant.dart';

extension MerchantPresentationX on Merchant {
  String get heroTag => 'merchant-$id';

  String get locationLabel => '$address, $city';

  String get earnRateLabel => '${earnRate.toStringAsFixed(1)} pts / \$1';

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.isEmpty ? '?' : parts.first[0].toUpperCase();
    }

    final first = parts.first.isEmpty ? '?' : parts.first[0];
    final last = parts.last.isEmpty ? '?' : parts.last[0];
    return (first + last).toUpperCase();
  }

  String get searchableText => <String>[
    name,
    address,
    city,
    openingHours,
    phoneNumber ?? '',
  ].join(' ').toLowerCase();

  bool get hasPhoneNumber => phoneNumber != null && phoneNumber!.isNotEmpty;

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
}
