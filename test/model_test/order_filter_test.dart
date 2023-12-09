import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/data/models/order_filter.dart';

void main() {
  group('OrderFilter', () {
    test('should select payment method', () {
      // Arrange
      final OrderFilter orderFilter = OrderFilter();
      const OrderFilterPaymentMethod paymentMethod =
          OrderFilterPaymentMethod.credit_card;

      // Act
      orderFilter.onSelectPaymentMethod(paymentMethod);

      // Assert
      expect(orderFilter.orderFilterPaymentMethods.first, paymentMethod);
    });

    test('should select specialist', () {
      // Arrange
      final OrderFilter orderFilter = OrderFilter();
      const String specialistId = '123';

      // Act
      orderFilter.onSelectSpecialist(specialistId);

      // Assert
      expect(orderFilter.specialistsIds.first, specialistId);
    });

    test('should select service', () {
      // Arrange
      final OrderFilter orderFilter = OrderFilter();
      const String serviceId = '456';

      // Act
      orderFilter.onSelectService(serviceId);

      // Assert
      expect(orderFilter.servicesIds.first, serviceId);
    });

    test('should select services group', () {
      // Arrange
      final OrderFilter orderFilter = OrderFilter();
      const String servicesGroupId = '789';

      // Act
      orderFilter.onSelectServicesPackage(servicesGroupId);

      // Assert
      expect(orderFilter.servicesPackageIds.first, servicesGroupId);
    });

    test('should services group deleted', () {
      // Arrange
      final OrderFilter orderFilter = OrderFilter();
      const String servicesGroupId = '789';

      // Act
      orderFilter.onSelectServicesPackage(servicesGroupId);
      orderFilter.onSelectServicesPackage(servicesGroupId);

      // Assert
      expect(orderFilter.servicesPackageIds.isEmpty, true);
    });
  });
}
