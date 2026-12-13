import 'package:flutter/material.dart';

import '../../models/grocery.dart';

class GroceryTile extends StatelessWidget {
  const GroceryTile({
    super.key,
    required this.grocery,
    required this.onLongPressed,
    required this.onTap,
  }) : isSelectable = false,
       isSelected = false;

  const GroceryTile.selectable({
    super.key,
    required this.grocery,
    required this.onTap,
    required this.isSelected,
  }) : isSelectable = true,
       onLongPressed = null;

  final Grocery grocery;
  final bool isSelectable;
  final bool isSelected;
  final void Function()? onTap;
  final void Function()? onLongPressed;

  Widget get _leading {
    if (isSelectable) {
      return Checkbox(
        value: isSelected,
        onChanged: (v) {
          onTap!();
        },
      );
    } else {
      return Container(
        decoration: BoxDecoration(color: grocery.category.color),
        height: 20,
        width: 20,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 16, right: 48),
        selected: isSelectable,
        onTap: onTap,
        onLongPress: onLongPressed,
        leading: _leading,
        title: Text(grocery.name),
        trailing: Text(grocery.quantity.toString()),
      ),
    );
  }
}
