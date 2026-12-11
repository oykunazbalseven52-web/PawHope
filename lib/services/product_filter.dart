import '../models/product.dart';
import '../models/shelter.dart';

enum ProductSort { defaultOrder, priceLowHigh, priceHighLow }

class ProductFilter {
  final String query;
  final String? categoryId;
  final bool urgentOnly;
  final String? shelterId;
  final ProductSort sort;
  const ProductFilter({
    this.query = '',
    this.categoryId,
    this.urgentOnly = false,
    this.shelterId,
    this.sort = ProductSort.defaultOrder,
  });

  List<Product> apply(
    List<Product> products,
    Map<String, Shelter> shelters,
    double Function(Product) remaining,
  ) {
    final text = query.trim().toLowerCase();
    bool urgent(Product p) => p.isUrgent && remaining(p) > 0;
    final result = products
        .where(
          (p) =>
              (text.isEmpty ||
                  [
                    p.name,
                    p.description,
                    shelters[p.shelterId]?.name ?? '',
                  ].any((value) => value.toLowerCase().contains(text))) &&
              (categoryId == null || p.categoryId == categoryId) &&
              (!urgentOnly || urgent(p)) &&
              (shelterId == null || p.shelterId == shelterId),
        )
        .toList();
    result.sort((a, b) {
      final comparison = switch (sort) {
        ProductSort.defaultOrder => (urgent(b) ? 1 : 0).compareTo(
          urgent(a) ? 1 : 0,
        ),
        ProductSort.priceLowHigh => a.priceMinor.compareTo(b.priceMinor),
        ProductSort.priceHighLow => b.priceMinor.compareTo(a.priceMinor),
      };
      if (comparison != 0) return comparison;
      final nameOrder = a.name.compareTo(b.name);
      return nameOrder != 0 ? nameOrder : a.id.compareTo(b.id);
    });
    return result;
  }
}
