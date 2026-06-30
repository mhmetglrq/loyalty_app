import 'package:flutter/foundation.dart';

import 'package:loyalty_app/core/error/result.dart';

import '../models/campaign.dart';
import '../models/user_campaign_progress.dart';

@immutable
class CampaignsSnapshot {
  const CampaignsSnapshot({
    required this.campaigns,
    required this.progressEntries,
    required this.loadedAt,
  });

  final List<Campaign> campaigns;
  final List<UserCampaignProgress> progressEntries;
  final DateTime loadedAt;

  Campaign? campaignById(String campaignId) {
    for (final campaign in campaigns) {
      if (campaign.id == campaignId) {
        return campaign;
      }
    }
    return null;
  }

  UserCampaignProgress? progressFor(String campaignId) {
    for (final progress in progressEntries) {
      if (progress.campaignId == campaignId) {
        return progress;
      }
    }
    return null;
  }

  List<Campaign> activeCampaigns() {
    return campaigns
        .where((campaign) => campaign.isLive)
        .toList(growable: false);
  }

  List<Campaign> flashOffers() {
    return campaigns
        .where((campaign) => campaign.flashOffer && campaign.isLive)
        .toList(growable: false);
  }

  List<Campaign> completedCampaigns() {
    return campaigns
        .where((campaign) => campaign.progress >= 1.0 || campaign.isExpired)
        .toList(growable: false);
  }

  CampaignsSnapshot copyWith({
    List<Campaign>? campaigns,
    List<UserCampaignProgress>? progressEntries,
    DateTime? loadedAt,
  }) {
    return CampaignsSnapshot(
      campaigns: List<Campaign>.unmodifiable(campaigns ?? this.campaigns),
      progressEntries: List<UserCampaignProgress>.unmodifiable(
        progressEntries ?? this.progressEntries,
      ),
      loadedAt: loadedAt ?? this.loadedAt,
    );
  }
}

abstract class CampaignsRepository {
  CampaignsSnapshot get cachedSnapshot;

  Future<Result<CampaignsSnapshot>> fetchCampaigns();

  Future<Result<Campaign>> fetchCampaign(String campaignId);
}
