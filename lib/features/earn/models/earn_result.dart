import 'package:flutter/foundation.dart';

enum EarnScanSource { camera, manual }

enum EarnMerchantCategory { dining, retail, travel, fuel, wellness, grocery }

@immutable
class EarnMerchant {
  const EarnMerchant({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.pointsPreview,
    required this.balanceAfter,
    required this.earnRate,
    required this.updatedAt,
    this.tagline = '',
    this.locationLabel = '',
    this.openHours = '',
  });

  final String id;
  final String code;
  final String name;
  final EarnMerchantCategory category;
  final int pointsPreview;
  final int balanceAfter;
  final String earnRate;
  final DateTime updatedAt;
  final String tagline;
  final String locationLabel;
  final String openHours;

  String get displayCode => code.toUpperCase();

  EarnMerchant copyWith({
    String? id,
    String? code,
    String? name,
    EarnMerchantCategory? category,
    int? pointsPreview,
    int? balanceAfter,
    String? earnRate,
    DateTime? updatedAt,
    String? tagline,
    String? locationLabel,
    String? openHours,
  }) {
    return EarnMerchant(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      category: category ?? this.category,
      pointsPreview: pointsPreview ?? this.pointsPreview,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      earnRate: earnRate ?? this.earnRate,
      updatedAt: updatedAt ?? this.updatedAt,
      tagline: tagline ?? this.tagline,
      locationLabel: locationLabel ?? this.locationLabel,
      openHours: openHours ?? this.openHours,
    );
  }
}

@immutable
class EarnResult {
  const EarnResult({
    required this.id,
    required this.merchantId,
    required this.merchantName,
    required this.merchantCode,
    required this.pointsEarned,
    required this.balanceBefore,
    required this.balanceAfter,
    required this.createdAt,
    required this.referenceCode,
    required this.source,
    this.earnRate = '',
  });

  final String id;
  final String merchantId;
  final String merchantName;
  final String merchantCode;
  final int pointsEarned;
  final int balanceBefore;
  final int balanceAfter;
  final DateTime createdAt;
  final String referenceCode;
  final EarnScanSource source;
  final String earnRate;

  bool get isManual => source == EarnScanSource.manual;

  String get balanceDeltaLabel => '+$pointsEarned';
}

@immutable
class EarnState {
  const EarnState({
    this.balance = 0,
    this.featuredMerchants = const <EarnMerchant>[],
    this.manualCode = '',
    this.selectedMerchant,
    this.lastResult,
    this.isSubmitting = false,
    this.isLoading = false,
    this.errorMessage = '',
    this.entrySource = EarnScanSource.camera,
  });

  final int balance;
  final List<EarnMerchant> featuredMerchants;
  final String manualCode;
  final EarnMerchant? selectedMerchant;
  final EarnResult? lastResult;
  final bool isSubmitting;
  final bool isLoading;
  final String errorMessage;
  final EarnScanSource entrySource;

  bool get hasSelection => selectedMerchant != null;

  bool get canConfirm => hasSelection && !isSubmitting;

  bool get hasSuccess => lastResult != null;

  EarnState copyWith({
    int? balance,
    List<EarnMerchant>? featuredMerchants,
    String? manualCode,
    EarnMerchant? selectedMerchant,
    bool clearSelectedMerchant = false,
    EarnResult? lastResult,
    bool clearLastResult = false,
    bool? isSubmitting,
    bool? isLoading,
    String? errorMessage,
    EarnScanSource? entrySource,
  }) {
    return EarnState(
      balance: balance ?? this.balance,
      featuredMerchants: featuredMerchants ?? this.featuredMerchants,
      manualCode: manualCode ?? this.manualCode,
      selectedMerchant: clearSelectedMerchant
          ? null
          : selectedMerchant ?? this.selectedMerchant,
      lastResult: clearLastResult ? null : lastResult ?? this.lastResult,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      entrySource: entrySource ?? this.entrySource,
    );
  }
}
