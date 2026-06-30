abstract class HiveTypeIds {
  static const int user = 1;
  static const int activityItem = 2;
  static const int reward = 3;
  static const int redeemedReward = 4;
  static const int transaction = 5;
  static const int campaign = 6;
  static const int merchant = 7;
  static const int userCampaignProgress = 8;

  static const Map<String, int> all = <String, int>{
    'user': user,
    'activityItem': activityItem,
    'reward': reward,
    'redeemedReward': redeemedReward,
    'transaction': transaction,
    'campaign': campaign,
    'merchant': merchant,
    'userCampaignProgress': userCampaignProgress,
  };
}
