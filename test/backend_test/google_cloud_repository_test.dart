// import 'package:flutter_test/flutter_test.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:three_poles_core_app/data/base/api_base.dart';
// import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
// import 'package:salon_template/data/repositories/google_cloud_repository.dart';

// void main() {
//   group('GoogleCloudRepository', () {
//     late GoogleCloudRepository repository;
//     final ApiBaseHelper apiBaseHelper = ApiBaseHelper.light(

//     );

//     setUp(() {
//       repository = GoogleCloudRepository(apiBaseHelper);
//     });

//     test('should return a list of places', () async {
//       // Arrange
//       const LatLng latLng = LatLng(24.724876, 46.761096);

//       // Act
//       final Either<ApiException, List<String>> result =
//           await repository.getPlaces(latLng);

//       result.fold(
//         (ApiException error) => print(error.message),
//         (List<String> places) => print(places),
//       );

//       // Assert
//       expect(result.isRight(), true);
//       expect(result.getOrElse(() => <String>[]), isA<List<String>>());
//     });
//   });
// }
