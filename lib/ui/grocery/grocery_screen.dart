import 'package:flutter/material.dart';
import 'package:grocery_project/models/grocery.dart';
import 'package:grocery_project/service/grocery_service.dart';
import 'package:grocery_project/ui/grocery/grocery_form.dart';
import 'package:grocery_project/ui/grocery/grocery_tile.dart';

enum Mode { normal, selection }

class GroceryScreen extends StatefulWidget {
  const GroceryScreen({super.key, required this.groceryService});

  final GroceryService groceryService;

  @override
  State<GroceryScreen> createState() {
    return _GroceryScreenState();
  }
}

class _GroceryScreenState extends State<GroceryScreen> {
  List<String> _selectedGroceryIds = [];
  Mode _mode = Mode.normal;

  int get _nSelected => _selectedGroceryIds.length;

  void _toggle(String id) {
    if (_selectedGroceryIds.contains(id)) {
      setState(() {
        _selectedGroceryIds.remove(id);
      });
    } else {
      setState(() {
        _selectedGroceryIds.add(id);
      });
    }
  }

  void _handleLongPressed(String id) {
    setState(() {
      _selectedGroceryIds.add(id);
      _mode = Mode.selection;
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _selectedGroceryIds.clear();
      _mode = Mode.normal;
    });
  }

  void _handleDeleteSelected() {
    for (String id in _selectedGroceryIds) {
      widget.groceryService.removeGrocery(id);
    }

    setState(() {
      _selectedGroceryIds.clear();
      _mode = Mode.normal;
    });
  }

  Future<void> _onCreateGrocery(BuildContext context) async {
    Grocery? newGrocery = await showModalBottomSheet<Grocery>(
      isScrollControlled: true,
      context: context,
      builder: (context) => GroceryForm(null),
    );

    // doc tell to check
    if (!context.mounted) return;
    // cancel
    if (newGrocery == null) return;

    widget.groceryService.addGrocery(newGrocery);
    setState(() {});
  }

  Future<void> _onEditGrocery(BuildContext context, Grocery g) async {
    Grocery? updatedGrocery = await showModalBottomSheet<Grocery>(
      isScrollControlled: true,
      context: context,
      builder: (context) => GroceryForm(g),
    );

    // doc tell to check
    if (!context.mounted) return;
    // cancel
    if (updatedGrocery == null) return;

    widget.groceryService.updateGrocery(updatedGrocery);
    setState(() {});
  }

  void onRemoveGrocery(Grocery grocery) {
    widget.groceryService.removeGrocery(grocery.id);
    setState(() {});
  }

  Widget _tile(Grocery grocery) => switch (_mode) {
    Mode.normal => Dismissible(
      key: ValueKey<String>(grocery.id),
      onDismissed: (_) {
        onRemoveGrocery(grocery);
      },
      child: GroceryTile(
        onTap: () {
          _onEditGrocery(context, grocery);
        },
        grocery: grocery,
        onLongPressed: () {
          _handleLongPressed(grocery.id);
        },
      ),
    ),
    Mode.selection => GroceryTile.selectable(
      key: ValueKey<String>(grocery.id),
      grocery: grocery,
      onTap: () {
        _toggle(grocery.id);
      },
      isSelected: _selectedGroceryIds.contains(grocery.id),
    ),
  };

  Widget get _content {
    List<Grocery> groceries = widget.groceryService.groceries;
    if (groceries.isEmpty) {
      return const Center(child: Text('No items added yet.'));
    }

    return switch (_mode) {
      Mode.normal => ReorderableListView.builder(
        onReorderItem: (oldIndex, newIndex) {
          widget.groceryService.reorderGrocery(oldIndex, newIndex);
          setState(() {});
        },
        itemCount: groceries.length,
        itemBuilder: (context, i) => _tile(groceries[i]),
      ),
      Mode.selection => ListView.builder(
        itemCount: groceries.length,
        itemBuilder: (context, i) => _tile(groceries[i]),
      ),
    };
  }

  AppBar get appBar {
    return (_mode == Mode.normal)
        ? AppBar(
            actions: [
              IconButton(
                onPressed: () {
                  _onCreateGrocery(context);
                },
                icon: Icon(Icons.add),
              ),
            ],
            title: const Text('Your Groceries'),
          )
        : AppBar(
            title: Text('${_nSelected.toString()} selected'),
            actions: [
              IconButton(
                onPressed: _handleDeleteSelected,
                icon: Icon(Icons.delete),
              ),
              IconButton(
                onPressed: _exitSelectionMode,
                icon: Icon(Icons.close),
              ),
            ],
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: appBar, body: _content);
  }
}
