import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/user.dart';

class UserRepository extends AbstractRepository {
  final String authEndpoint = Endpoints.authentication;
  final String userEndpoint = Endpoints.user;

  UserRepository({
    required super.apiBaseHelper,
  });

  /// Login user.
  /// - [phoneNumber] is the phone number of the user.
  Future<Either<ApiException, User>> login(String phoneNumber) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper.post(
        endpoint: authEndpoint,
        body: <String, dynamic>{
          'phone_number': phoneNumber,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        return Right<ApiException, User>(User.fromJson(response['data']));
      } else {
        return Left<ApiException, User>(
          UnknownException(
            message: response['message'],
            url: authEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, User>(error);
    } catch (error) {
      return Left<ApiException, User>(
        UnknownException(message: error.toString(), url: authEndpoint),
      );
    }
  }
}
