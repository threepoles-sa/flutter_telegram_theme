import 'package:salon_template/data/models/user.dart';

extension UserListX on List<User> {
  List<User> getActive({List<BigInt>? exceptIds}) => (exceptIds != null
          ? where(
              (User user) =>
                  user.isActivated || exceptIds.contains(user.id),
            )
          : where((User user) => user.isActivated))
      .toList();

  List<User> getInactive({List<BigInt>? exceptIds}) => (exceptIds != null
          ? where(
              (User user) =>
                  !user.isActivated || exceptIds.contains(user.id),
            )
          : where((User user) => !user.isActivated))
      .toList();
}
