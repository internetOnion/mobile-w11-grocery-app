import 'package:grocery_project/models/grocery.dart';

class GroceryService {
  final List<Grocery> _groceries = [
    Grocery(name: 'Milk', quantity: 1, category: GroceryCategory.dairy),
    Grocery(name: 'Bananas', quantity: 5, category: GroceryCategory.fruit),
    Grocery(name: 'Shampoo', quantity: 5, category: GroceryCategory.hygiene),
  ];

  List<Grocery> get groceries => List.unmodifiable(_groceries);

  void addGrocery(Grocery grocery) {
    _groceries.add(grocery);
  }

  void removeGrocery(String groceryId) {
    final Grocery? grocery = _getGroceryFor(groceryId);
    if (grocery == null) {
      throw Exception("Cannot find grocery for id $groceryId");
    }
    _groceries.remove(grocery);
  }

  void updateGrocery(Grocery newGrocery) {
    int i = groceries.indexWhere((g) => g.id == newGrocery.id);
    if (i == -1) {
      throw Exception("Cannot find grocery");
    }
    _groceries[i] = newGrocery;
  }

  void reorderGrocery(int oldIndex, int newIndex) {
    final Grocery g = _groceries.removeAt(oldIndex);
    _groceries.insert(newIndex, g);
  }

  Grocery? _getGroceryFor(String id) {
    return _groceries.where((element) => element.id == id).firstOrNull;
  }
}
