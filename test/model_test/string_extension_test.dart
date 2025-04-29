import 'package:flutter_test/flutter_test.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

void main() {
  group('StringExtension', () {
    test('capitalize should capitalize each word inside string', () {
      // Arrange
      const String input = 'your name';
      const String expectedOutput = 'Your Name';

      // Act
      final String result = input.capitalize;

      // Assert
      expect(result, expectedOutput);
    });

    test('capitalize should not modify string if it is blank', () {
      // Arrange
      const String input = '';
      const String expectedOutput = '';

      // Act
      final String result = input.capitalize;

      // Assert
      expect(result, expectedOutput);
    });

    test(
        'capitalizeFirst should uppercase first letter inside string and let the others lowercase',
        () {
      // Arrange
      const String input = 'your name';
      const String expectedOutput = 'Your name';

      // Act
      final String result = input.capitalizeFirst;

      // Assert
      expect(result, expectedOutput);
    });

    test('capitalizeFirst should not modify string if it is blank', () {
      // Arrange
      const String input = '';
      const String expectedOutput = '';

      // Act
      final String result = input.capitalizeFirst;

      // Assert
      expect(result, expectedOutput);
    });

    test('isEmail should return true for valid email', () {
      // Arrange
      const String email = 'test@example.com';

      // Act
      final bool result = email.isEmail;

      // Assert
      expect(result, true);
    });

    test('isEmail should return true for valid email', () {
      // Arrange
      const String email = 'test@example.';

      // Act
      final bool result = email.isEmail;

      // Assert
      expect(result, false);
    });

    test('isEmail should return false for invalid email', () {
      // Arrange
      const String email = 'test@example';

      // Act
      final bool result = email.isEmail;

      // Assert
      expect(result, false);
    });

    // Test [isDateTime] extension
    test('isDateTime should return true for valid date time', () {
      // Arrange
      const String dateTime = '2021-09-09';

      // Act
      final bool result = dateTime.isDateTime;

      // Assert
      expect(result, true);
    });

    test('isEmail should return true for valid email', () {
      // Arrange
      const String email = 'test@example.com';

      // Act
      final bool result = email.isEmail;

      // Assert
      expect(result, true);
    });

    test('isEmail should return true for valid email', () {
      // Arrange
      const String email = 'test@example.';

      // Act
      final bool result = email.isEmail;

      // Assert
      expect(result, false);
    });

    test('isEmail should return false for invalid email', () {
      // Arrange
      const String email = 'test@example';

      // Act
      final bool result = email.isEmail;

      // Assert
      expect(result, false);
    });

    test('isDateTime should return true for valid date time', () {
      // Arrange
      const String dateTime = '2021-09-09';

      // Act
      final bool result = dateTime.isDateTime;

      // Assert
      expect(result, true);
    });

    test('isMD5 should return true for valid MD5 hash', () {
      // Arrange
      const String md5Hash = 'd41d8cd98f00b204e9800998ecf8427e';

      // Act
      final bool result = md5Hash.isMD5;

      // Assert
      expect(result, true);
    });

    test('isMD5 should return false for invalid MD5 hash', () {
      // Arrange
      const String md5Hash = 'invalidmd5hash';

      // Act
      final bool result = md5Hash.isMD5;

      // Assert
      expect(result, false);
    });

    test('isSHA1 should return true for valid SHA1 hash', () {
      // Arrange
      const String sha1Hash = '2ef7bde608ce5404e97d5f042f95f89f1c232871';

      // Act
      final bool result = sha1Hash.isSHA1;

      // Assert
      expect(result, true);
    });

    test('isSHA1 should return false for invalid SHA1 hash', () {
      // Arrange
      const String sha1Hash = 'invalidsha1hash';

      // Act
      final bool result = sha1Hash.isSHA1;

      // Assert
      expect(result, false);
    });

    test('isSHA256 should return true for valid SHA256 hash', () {
      // Arrange
      const String sha256Hash =
          '2ef7bde608ce5404e97d5f042f95f89f1c232871a9b9b4f9b4f9b4f9b4f9b4f9';

      // Act
      final bool result = sha256Hash.isSHA256;

      // Assert
      expect(result, true);
    });

    test('isSHA256 should return false for invalid SHA256 hash', () {
      // Arrange
      const String sha256Hash = 'invalidsha256hash';

      // Act
      final bool result = sha256Hash.isSHA256;

      // Assert
      expect(result, false);
    });

    test('isSHA512 should return true for valid SHA512 hash', () {
      // Arrange
      const String sha512Hash =
          '2ef7bde608ce5404e97d5f042f95f89f1c232871a9b9b4f9b4f9b4f9b4f9b4f92ef7bde608ce5404e97d5f042f95f89f1c232871a9b9b4f9b4f9b4f9b4f9b4f9';

      // Act
      final bool result = sha512Hash.isSHA512;

      // Assert
      expect(result, true);
    });

    test('isSHA512 should return false for invalid SHA512 hash', () {
      // Arrange
      const String sha512Hash = 'invalidsha512hash';

      // Act
      final bool result = sha512Hash.isSHA512;

      // Assert
      expect(result, false);
    });

    test('isPhoneNumber should return true for valid phone number', () {
      // Arrange
      const String phoneNumber = '1234567890';

      // Act
      final bool result = phoneNumber.isPhoneNumber;

      // Assert
      expect(result, true);
    });

    test('isPhoneNumber should return false for invalid phone number', () {
      // Arrange
      const String phoneNumber = 'invalidphonenumber';

      // Act
      final bool result = phoneNumber.isPhoneNumber;

      // Assert
      expect(result, false);
    });

    test('isImage should return true for valid image file', () {
      // Arrange
      const String imageFile = 'image.jpg';

      // Act
      final bool result = imageFile.isImage;

      // Assert
      expect(result, true);
    });

    test('isImage should return false for invalid image file', () {
      // Arrange
      const String imageFile = 'invalidimagefile';

      // Act
      final bool result = imageFile.isImage;

      // Assert
      expect(result, false);
    });

    test('isVideo should return true for valid video file', () {
      // Arrange
      const String videoFile = 'video.mp4';

      // Act
      final bool result = videoFile.isVideo;

      // Assert
      expect(result, true);
    });

    test('isVideo should return false for invalid video file', () {
      // Arrange
      const String videoFile = 'invalidvideofile';

      // Act
      final bool result = videoFile.isVideo;

      // Assert
      expect(result, false);
    });

    // Test [isInt] extension
    test('isInt should return true for valid integer', () {
      // Arrange
      const String integer = '123';

      // Act
      final bool result = integer.isInt;

      // Assert
      expect(result, true);
    });

    test('isInt should return true for valid negative integer', () {
      // Arrange
      const String integer = '-123';

      // Act
      final bool result = integer.isInt;

      // Assert
      expect(result, true);
    });

    test('isInt should return false for invalid integer', () {
      // Arrange
      const String integer = '123.45';

      // Act
      final bool result = integer.isInt;

      // Assert
      expect(result, false);
    });

    // Test [toInt] extension
    test('toInt should return integer value for valid integer', () {
      // Arrange
      const String integer = '123';

      // Act
      final int? result = integer.toInt();

      // Assert
      expect(result, 123);
    });

    test('toInt should return null for invalid integer', () {
      // Arrange
      const String integer = '123.45';

      // Act
      final int? result = integer.toInt();

      // Assert
      expect(result, null);
    });

    // Test [isDouble] extension
    test('isDouble should return true for valid double', () {
      // Arrange
      const String doubleValue = '123.45';

      // Act
      final bool result = doubleValue.isDouble;

      // Assert
      expect(result, true);
    });

    test('isDouble should return true for valid negative double', () {
      // Arrange
      const String doubleValue = '-123.45';

      // Act
      final bool result = doubleValue.isDouble;

      // Assert
      expect(result, true);
    });

    test('isDouble should return false for invalid double', () {
      // Arrange
      const String doubleValue = '123.45.67';

      // Act
      final bool result = doubleValue.isDouble;

      // Assert
      expect(result, false);
    });

    // Test [toDouble] extension
    test('toDouble should return double value for valid double', () {
      // Arrange
      const String doubleValue = '123.45';

      // Act
      final double? result = doubleValue.toDouble();

      // Assert
      expect(result, 123.45);
    });

    test('toDouble should return null for invalid double', () {
      // Arrange
      const String doubleValue = '123.45.67';

      // Act
      final double? result = doubleValue.toDouble();

      // Assert
      expect(result, null);
    });
  });
}
