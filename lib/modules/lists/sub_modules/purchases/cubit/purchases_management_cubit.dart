import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/extensions/purchase_invoice_list_x.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';

part 'purchases_management_state.dart';

class PurchasesManagementCubit extends Cubit<PurchasesManagementState> {
  final PurchasesRepository _purchasesRepository;

  PurchasesManagementCubit(
    PurchasesRepository purchasesRepository,
  )   : _purchasesRepository = purchasesRepository,
        super(
          const PurchasesManagementState(
            purchases: <Purchase>[],
            dailyPurchases: <String, List<Purchase>>{},
          ),
        );

  Future<void> updatePurchases() async {
    // TODO: implement updatePurchases, and remove these lines
    final List<Purchase> purchases=<Purchase>[
          Purchase(
            salonId: BigInt.from(0),
            creatorId: BigInt.from(0),
            isCreatorSpecialist: false,
            isForSpecialist: true,
            forWhoId: BigInt.from(0),
            products: <Product>[
              const Product(
                arName: 'منتج',
                enName: 'product',
                description: 'description',
                cost: 100,
                totalCost: 100,
                quantity: 2,
              ),
            ],
            totalPriceCredit: 50,
            totalPriceCash: 50,
            totalPrice: 100,
            actualPrice: 100,
            discount: 0,
            totalTax: 1,
            tax: 15,
            paymentMethod: 'cash',
            localInvoiceId: BigInt.from(0),
            createdAt: DateTime.now(),
            boughtAt: DateTime.now(),
            isCanceled: false,
          ),
          Purchase(
            salonId: BigInt.from(1),
            creatorId: BigInt.from(1),
            isCreatorSpecialist: false,
            isForSpecialist: true,
            forWhoId: BigInt.from(1),
            products: <Product>[
              const Product(
                arName: 'منتج',
                enName: 'product',
                description: 'description',
                cost: 100,
                totalCost: 100,
                quantity: 2,
              ),
            ],
            totalPriceCredit: 50,
            totalPriceCash: 50,
            totalPrice: 100,
            actualPrice: 100,
            discount: 0,
            totalTax: 1,
            tax: 15,
            paymentMethod: 'cash',
            localInvoiceId: BigInt.from(0),
            createdAt: DateTime.now(),
            boughtAt: DateTime.now(),
            isCanceled: true,
          ),
          Purchase(
            salonId: BigInt.from(2),
            creatorId: BigInt.from(2),
            isCreatorSpecialist: false,
            isForSpecialist: true,
            forWhoId: BigInt.from(2),
            products: <Product>[
              const Product(
                arName: 'كريم',
                enName: 'cream',
                description: 'description',
                cost: 100,
                totalCost: 100,
                quantity: 2,
              ),
              const Product(
                arName: '1منتج',
                enName: 'product2',
                description: 'description',
                cost: 100,
                totalCost: 100,
                quantity: 2,
              ),
            ],
            totalPriceCredit: 50,
            totalPriceCash: 50,
            totalPrice: 100,
            actualPrice: 100,
            discount: 0,
            totalTax: 1,
            tax: 15,
            paymentMethod: 'cash',
            localInvoiceId: BigInt.from(0),
            createdAt: DateTime.now(),
            boughtAt: DateTime.now(),
            isCanceled: false,
          ),
        ];
    emit(
      state.copyWith(
        purchases: purchases,
        dailyPurchases: purchases.groupIntoDays(),
      ),
    );

    // final List<Purchase> purchases = await _purchasesRepository.getPurchases();
    // final Map<String, List<Purchase>> dailyPurchases = purchases.groupBy((Purchase purchase) => purchase.date.toString().substring(0, 10));
    // emit(state.copyWith(
    //   purchases: purchases,
    //   dailyPurchases: dailyPurchases,
    // ));
  }
}
