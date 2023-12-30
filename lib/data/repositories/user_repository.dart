import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/user.dart';

class UserRepository extends AbstractRepository {
  final String authEndpoint = Endpoints.authentication;
  final String userEndpoint = Endpoints.user;

  UserRepository({
    required super.apiBaseHelper,
  });
}
