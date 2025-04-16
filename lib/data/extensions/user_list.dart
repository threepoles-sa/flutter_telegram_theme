import 'package:sharik_app_core/data/models/user.dart';

extension UserListX on List<User> {
  List<User> getActive({List<String>? exceptIds}) => (exceptIds != null
          ? where(
              (User user) => user.isActivated || exceptIds.contains(user.id),
            )
          : where((User user) => user.isActivated))
      .toList();

  List<User> getInactive({List<String>? exceptIds}) => (exceptIds != null
          ? where(
              (User user) => !user.isActivated || exceptIds.contains(user.id),
            )
          : where((User user) => !user.isActivated))
      .toList();

  /// Get users' ids.
  List<String> get ids => map((User user) => user.id ?? '').toList();
}
