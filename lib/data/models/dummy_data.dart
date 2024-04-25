import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/period.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/supplier.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/models/week_day.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

/// This class provides a list of dummy data that can be used in the application.
/// The data is used to populate the UI and simulate real-world scenarios.
/// It helps to test the application without using real data and without connecting to the server.
///
final class DummyData {
  const DummyData._();

  /// A list of dummy user data.
  static const List<User> users = <User>[
    User(
      id: '0',
      name: 'علي',
      email: 'ali@test.com',
      role: UserRole.admin,
      phoneNumber: '+966511111111',
      hasPassword: false,
      nationality: 'SA',
      isActivated: true,
    ),
    User(
      id: '2',
      name: 'أحمد',
      email: 'ahmed@test.com',
      role: UserRole.supervisor,
      phoneNumber: '+966533333333',
      hasPassword: true,
      nationality: 'EG',
      isActivated: true,
    ),
    User(
      id: '1',
      name: 'محمد',
      email: 'mohammed@test.com',
      role: UserRole.specialist,
      phoneNumber: '+966522222222',
      hasPassword: true,
      nationality: 'PH',
      isActivated: true,
    ),
  ];

  /// Get users with the role isn't [UserRole.admin].
  static List<User> get usersWithoutAdmin =>
      users.where((User user) => user.role != UserRole.admin).toList();

  /// A list of dummy services data.
  static List<Service> services = <Service>[
    Service(
      id: '0',
      name: 'حلاقة شعر',
      price: 15,
      orderCount: 0,
      isActive: true,
      time: 20,
    ),
    Service(
      id: '1',
      name: 'صنفرة الوجه',
      price: 20,
      orderCount: 1,
      isActive: true,
      time: 60,
    ),
    Service(
      id: '2',
      name: 'صبغة شعر',
      price: 50,
      orderCount: 2,
      isActive: true,
      time: 30,
    ),
    Service(
      id: '3',
      name: 'سيشوار الشعر',
      price: 30,
      orderCount: 3,
      isActive: true,
      time: 40,
    ),
  ];

  /// A list of dummy services packages data.
  static List<ServicesPackage> servicesPackages = <ServicesPackage>[
    ServicesPackage(
      id: '0',
      name: 'باقة 1',
      price: 60,
      orderCount: 0,
      isActive: true,
      services: <Service>[
        services[0],
        services[1],
      ],
    ),
    ServicesPackage(
      id: '1',
      name: 'باقة 2',
      price: 40,
      orderCount: 1,
      isActive: true,
      services: <Service>[
        services[2],
        services[3],
      ],
    ),
  ];

  /// A list of dummy purchases suppliers data.
  static const List<Supplier> suppliers = <Supplier>[
    Supplier(
      id: '0',
      name: 'مستلزمات الصالون',
      phoneNumber: ' +966511111111',
    ),
    Supplier(
      id: '1',
      name: 'مستلزمات الشعر',
      phoneNumber: ' +966522222222',
    ),
  ];

  /// A list of dummy contracts data.
  static List<Contract> contracts = <Contract>[
    Contract(
      specialistId: '1',
      salary: 1000,
      type: ContractType.salary_only,
      isActive: false,
      createdTime: DateTime(2021, 1, 1),
    ),
    Contract(
      specialistId: '1',
      percentage: 0.1,
      type: ContractType.percentage_only,
      isActive: false,
      createdTime: DateTime(2022, 1, 1),
    ),
    Contract(
      specialistId: '1',
      percentage: 0.2,
      salary: 4000,
      type: ContractType.salary_percentage_of_income,
      isActive: false,
      createdTime: DateTime(2023, 1, 1),
    ),
    Contract(
      specialistId: '1',
      percentage: 0.3,
      salary: 5000,
      type: ContractType.salary_percentage_of_income,
      isActive: true,
      createdTime: DateTime(2024, 1, 1),
    ),
  ];

  /// A list of dummy incentives data.
  static List<Incentive> incentives = <Incentive>[
    Incentive(
      id: '0',
      specialistId: '1',
      exchangeDate: DateTime(2021, 1, 1),
      createdTime: DateTime(2020, 1, 1),
      amount: 500,
      note: 'مكافأة',
      isIncentive: true,
    ),
    Incentive(
      id: '1',
      specialistId: '1',
      exchangeDate: DateTime.now().add(const Duration(days: 2)),
      createdTime: DateTime.now(),
      amount: 200,
      isIncentive: false,
      note: 'غياب',
    ),
  ];

  /// Opening hours for the salon.
  static List<WeekDay> openingHours = <WeekDay>[
    WeekDay(
      index: 0,
      name: LocaleKeys.sunday,
      isOpen: true,
      periods: <Period>[
        Period(
          from: DateTime(2024, 1, 1, 6, 0),
          to: DateTime(2024, 1, 1, 13, 0),
        ),
        Period(
          from: DateTime(2024, 1, 1, 16, 0),
          to: DateTime(2024, 1, 1, 22, 0),
        ),
      ],
    ),
    WeekDay(
      index: 1,
      name: LocaleKeys.monday,
      isOpen: true,
      periods: <Period>[
        Period(
          from: DateTime(2024, 1, 1, 6, 0),
          to: DateTime(2024, 1, 1, 13, 0),
        ),
        Period(
          from: DateTime(2024, 1, 1, 16, 0),
          to: DateTime(2024, 1, 1, 22, 0),
        ),
      ],
    ),
    WeekDay(
      index: 2,
      name: LocaleKeys.tuesday,
      isOpen: true,
      periods: <Period>[
        Period(
          from: DateTime(2024, 1, 1, 6, 0),
          to: DateTime(2024, 1, 1, 13, 0),
        ),
        Period(
          from: DateTime(2024, 1, 1, 16, 0),
          to: DateTime(2024, 1, 1, 22, 0),
        ),
      ],
    ),
    WeekDay(
      index: 3,
      name: LocaleKeys.wednesday,
      isOpen: true,
      periods: <Period>[
        Period(
          from: DateTime(2024, 1, 1, 6, 0),
          to: DateTime(2024, 1, 1, 13, 0),
        ),
        Period(
          from: DateTime(2024, 1, 1, 16, 0),
          to: DateTime(2024, 1, 1, 22, 0),
        ),
      ],
    ),
    WeekDay(
      index: 4,
      name: LocaleKeys.thursday,
      isOpen: true,
      periods: <Period>[
        Period(
          from: DateTime(2024, 1, 1, 6, 0),
          to: DateTime(2024, 1, 1, 13, 0),
        ),
        Period(
          from: DateTime(2024, 1, 1, 16, 0),
          to: DateTime(2024, 1, 1, 22, 0),
        ),
      ],
    ),
    const WeekDay(
      index: 5,
      name: LocaleKeys.friday,
      isOpen: false,
      periods: <Period>[],
    ),
    WeekDay(
      index: 6,
      name: LocaleKeys.saturday,
      isOpen: true,
      periods: <Period>[
        Period(
          from: DateTime(2024, 1, 1, 6, 0),
          to: DateTime(2024, 1, 1, 13, 0),
        ),
        Period(
          from: DateTime(2024, 1, 1, 16, 0),
          to: DateTime(2024, 1, 1, 22, 0),
        ),
      ],
    ),
  ];
}
