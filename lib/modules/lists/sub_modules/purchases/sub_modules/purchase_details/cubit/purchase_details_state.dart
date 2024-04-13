part of 'purchase_details_cubit.dart';

class PurchaseDetailsState extends Equatable {
  final Purchase purchase;

  const PurchaseDetailsState({required this.purchase});

  @override
  List<Object> get props => <Object>[
        purchase,
      ];
}
