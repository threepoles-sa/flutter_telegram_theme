import 'package:salon_template/data/models/product.dart';

extension ProductsList on List<Product> {
  /// Return the total cost of all products.
  ///
  double get getTotalCost {
    double total = 0;
    for (Product product in this) {
      total += product.quantity * product.cost;
    }
    return total;
  }
}
