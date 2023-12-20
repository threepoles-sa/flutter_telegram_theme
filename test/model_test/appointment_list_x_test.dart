import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/data/extensions/appointment_list_x.dart';
import 'package:salon_template/data/models/appointment.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/specialist.dart';

void main() {
  group('AppointmentList', () {
    // Test getSpecialistsIncomeDetails and getSpecialistsIncomeDetails2 in unit test
    test(
      'getSpecialistsIncomeDetails',
      () {
        final List<Appointment> appointments = <Appointment>[
          Appointment(
            id: '1',
            specialistId: '1',
            totalPrice: 200,
            totalPriceCredit: 100,
            totalPriceCash: 100,
            isAccepted: true,
            appointmentId: 5,
            salonId: '',
            salonImage: '',
            salonName: '',
            actualPrice: 44,
            discount: 323,
            closingCause: '',
            totalTax: 33,
            startTime: DateTime.now(),
            tax: 32,
            finishTime: DateTime.now(),
            date: DateTime.now(),
            active: false,
            isDeleted: false,
            createdBy: 'specialist',
            services: <Service>const <>[],
            timeCreated: DateTime.now(),
            servicesPackage: <ServicesPackage>const <>[],
            paymentMethod: '',
            salonPos: PlaceGeometry(
              geohash: '',
              latitude: 3,
              longitude: 2,
            ),
          ),
          Appointment(
            id: '2',
            specialistId: '2',
            totalPrice: 100,
            totalPriceCredit: 50,
            totalPriceCash: 50,
            isAccepted: true,
            appointmentId: 5,
            salonId: '',
            salonImage: '',
            salonName: '',
            actualPrice: 44,
            discount: 323,
            closingCause: '',
            totalTax: 33,
            startTime: DateTime.now(),
            tax: 32,
            finishTime: DateTime.now(),
            date: DateTime.now(),
            active: false,
            isDeleted: false,
            createdBy: 'specialist',
            services: <Service>const <>[],
            timeCreated: DateTime.now(),
            servicesPackage: <ServicesPackage>const <>[],
            paymentMethod: '',
            salonPos: PlaceGeometry(
              geohash: '',
              latitude: 3,
              longitude: 2,
            ),
          ),
          Appointment(
            id: '3',
            specialistId: '3',
            totalPrice: 0,
            totalPriceCredit: 0,
            totalPriceCash: 0,
            isAccepted: true,
            appointmentId: 5,
            salonId: '',
            salonImage: '',
            salonName: '',
            actualPrice: 44,
            discount: 323,
            closingCause: '',
            totalTax: 33,
            startTime: DateTime.now(),
            tax: 32,
            finishTime: DateTime.now(),
            date: DateTime.now(),
            active: false,
            isDeleted: false,
            createdBy: 'specialist',
            services: <Service>const <>[],
            timeCreated: DateTime.now(),
            servicesPackage: <ServicesPackage>const <>[],
            paymentMethod: '',
            salonPos: PlaceGeometry(
              geohash: '',
              latitude: 3,
              longitude: 2,
            ),
          ),
        ];
        final List<Specialist> specialists = <Specialist>[
          Specialist(
            id: '1',
            salonId: '',
            name: 'd',
            nationality: 'd',
            avgWaitTime: 6,
            phoneNumber: '333',
            active: true,
          ),
          Specialist(
            id: '2',
            salonId: '',
            name: 'd',
            nationality: 'd',
            avgWaitTime: 6,
            phoneNumber: '333',
            active: true,
          ),
          Specialist(
            id: '3',
            salonId: '',
            name: 'd',
            nationality: 'd',
            avgWaitTime: 6,
            phoneNumber: '333',
            active: true,
          ),
          Specialist(
            id: '4',
            salonId: '',
            name: 'd',
            nationality: 'd',
            avgWaitTime: 6,
            phoneNumber: '333',
            active: true,
          ),
        ];
        final Map<Specialist, Map<String, double>> expected =
            <Specialist, Map<String, double>>{
          Specialist(
            id: '1',
            salonId: '',
            name: 'd',
            nationality: 'd',
            avgWaitTime: 6,
            phoneNumber: '333',
            active: true,
          ): <String, double>{
            'total': 200,
            'credit': 100,
            'cash': 100,
          },
          Specialist(
            id: '2',
            salonId: '',
            name: 'd',
            nationality: 'd',
            avgWaitTime: 6,
            phoneNumber: '333',
            active: true,
          ): <String, double>{
            'total': 100,
            'credit': 50,
            'cash': 50,
          },
          Specialist(
            id: '3',
            salonId: '',
            name: 'd',
            nationality: 'd',
            avgWaitTime: 6,
            phoneNumber: '333',
            active: true,
          ): <String, double>{
            'total': 0,
            'credit': 0,
            'cash': 0,
          },
          Specialist(
            id: '4',
            salonId: '',
            name: 'd',
            nationality: 'd',
            avgWaitTime: 6,
            phoneNumber: '333',
            active: true,
          ): <String, double>{
            'total': 0,
            'credit': 0,
            'cash': 0,
          },
        };
        final Map<Specialist, Map<String, double>> actual =
            appointments.getSpecialistsIncomeDetails(
          specialistList: specialists,
        );
        expect(actual, expected);
      },
    );
  });
}
