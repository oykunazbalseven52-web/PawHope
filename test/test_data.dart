import 'dart:io';

import 'package:pawhope/services/data_service.dart';

AppData loadTestData() => DataService.fromStrings(
  categoriesJson: File('assets/data/categories.json').readAsStringSync(),
  sheltersJson: File('assets/data/shelters.json').readAsStringSync(),
  productsJson: File('assets/data/products.json').readAsStringSync(),
);
