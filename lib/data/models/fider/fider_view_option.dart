/// Fider view options for ordering posts
/// Documentation: https://docs.fider.io/api/posts#list-posts
import 'package:easy_localization/easy_localization.dart';
import '../../translations/locale_keys.g.dart';

enum FiderViewOption {
  all,
  recent,
  myVotes,
  mostWanted,
  mostDiscussed,
  trending,
  planned,
  started,
  completed,
  declined;

  String get apiValue {
    switch (this) {
      case FiderViewOption.all:
        return 'all';
      case FiderViewOption.recent:
        return 'recent';
      case FiderViewOption.myVotes:
        return 'my-votes';
      case FiderViewOption.mostWanted:
        return 'most-wanted';
      case FiderViewOption.mostDiscussed:
        return 'most-discussed';
      case FiderViewOption.trending:
        return 'trending';
      case FiderViewOption.planned:
        return 'planned';
      case FiderViewOption.started:
        return 'started';
      case FiderViewOption.completed:
        return 'completed';
      case FiderViewOption.declined:
        return 'declined';
    }
  }

  String get title {
    switch (this) {
      case FiderViewOption.all:
        return LocaleKeys.order_posts_all.tr();
      case FiderViewOption.recent:
        return LocaleKeys.order_posts_recent.tr();
      case FiderViewOption.myVotes:
        return LocaleKeys.order_posts_my_votes.tr();
      case FiderViewOption.mostWanted:
        return LocaleKeys.order_posts_most_wanted.tr();
      case FiderViewOption.mostDiscussed:
        return LocaleKeys.order_posts_most_discussed.tr();
      case FiderViewOption.trending:
        return LocaleKeys.order_posts_trending.tr();
      case FiderViewOption.planned:
        return LocaleKeys.order_posts_planned.tr();
      case FiderViewOption.started:
        return LocaleKeys.order_posts_started.tr();
      case FiderViewOption.completed:
        return LocaleKeys.order_posts_completed.tr();
      case FiderViewOption.declined:
        return LocaleKeys.order_posts_declined.tr();
    }
  }

  static FiderViewOption? fromApiValue(String? value) {
    if (value == null) {
      return null;
    }
    final FiderViewOption result = FiderViewOption.values.firstWhere(
      (FiderViewOption option) => option.apiValue == value,
      orElse: () => FiderViewOption.all,
    );
    return result;
  }
}
