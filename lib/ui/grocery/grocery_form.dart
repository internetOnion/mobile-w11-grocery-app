import 'package:flutter/material.dart';
import 'package:grocery_project/models/grocery.dart';

class GroceryForm extends StatefulWidget {
  const GroceryForm(this.grocery, {super.key});

  final Grocery? grocery;

  @override
  State<GroceryForm> createState() => _GroceryFormState();
}

class _GroceryFormState extends State<GroceryForm> {
  late String name;
  late String quantityStr;
  late GroceryCategory selectedCat;

  // handle name
  bool get showNameMessage => name.isNotEmpty;
  bool get isValidName =>
      name.length >= 5 && name.toLowerCase().contains("ronan");
  Color get nameMessageColor => isValidName ? Colors.green : Colors.red;
  String get nameMessage =>
      isValidName ? "Valid" : "5 chars min and should contain ronan";

  bool get isEditMode => widget.grocery != null;

  // handle quantity
  bool get showQuantityMessage => quantityStr.isNotEmpty;
  bool get isValidQuantity {
    int? quantity = int.tryParse(quantityStr);
    if (quantity == null) {
      return false;
    }
    if (quantity < 5 || quantity > 10) {
      return false;
    }

    return true;
  }

  Color get quantityMessageColor => isValidQuantity ? Colors.green : Colors.red;
  String get quantityMessage => isValidQuantity
      ? "Valid"
      : "Quantity must be a number and between 5 and 10";

  bool get isValidForm => isValidQuantity && isValidName;

  void onConfirm() {
    // we know that quntityStr is an int for sure since we already validate it
    int quantity = int.parse(quantityStr);

    Grocery? existingGrocery = widget.grocery;
    Grocery g = existingGrocery != null
        ? existingGrocery.copyWith(
            name: name,
            quantity: quantity,
            category: selectedCat,
          )
        : Grocery(name: name, quantity: quantity, category: selectedCat);

    Navigator.pop<Grocery>(context, g);
  }

  void onCancel() {
    // Close the modal
    Navigator.pop(context);
  }

  void onNameChanged(String newValue) {
    setState(() {
      name = newValue;
    });
  }

  void onQuantityChange(String value) {
    setState(() {
      quantityStr = value;
    });
  }

  @override
  void initState() {
    super.initState();

    final Grocery? grocery = widget.grocery;
    if (grocery == null) {
      name = "";
      quantityStr = "";
      selectedCat = GroceryCategory.fruit;
    } else {
      name = grocery.name;
      quantityStr = grocery.quantity.toString();
      selectedCat = grocery.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          isEditMode
              ? Text("Edit item", style: TextStyle(fontSize: 20))
              : Text("Add a new item", style: TextStyle(fontSize: 20)),

          TextFormField(
            initialValue: name,
            decoration: InputDecoration(label: Text("Name")),
            onChanged: onNameChanged,
          ),
          if (showNameMessage)
            Text(nameMessage, style: TextStyle(color: nameMessageColor)),

          TextFormField(
            initialValue: quantityStr,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(label: Text("Quantity")),
            onChanged: onQuantityChange,
          ),
          if (showQuantityMessage)
            Text(
              quantityMessage,
              style: TextStyle(color: quantityMessageColor),
            ),

          DropdownButton<GroceryCategory>(
            isExpanded: true,
            value: selectedCat,
            items: GroceryCategory.values
                .map(
                  (cat) => DropdownMenuItem(
                    value: cat,
                    child: Row(
                      children: [
                        Container(width: 20, height: 20, color: cat.color),
                        SizedBox(width: 8),
                        Text(cat.label),
                      ],
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedCat = value;
              });
            },
          ),

          Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(onPressed: onCancel, child: Text("Cancel")),
              SizedBox(width: 10),
              ElevatedButton(
                onPressed: isValidForm ? onConfirm : null,
                child: isEditMode ? Text("Edit") : Text("Create"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
