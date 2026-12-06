/*
widgets.dart
Custom reusable widgets used by the home page.
Each interactive widget returns its value to the home page using a callback function.

 - MyTextField   : text field to enter the number of servings
 - RecipeDropdown: dropdown menu to choose a recipe
 - UnitRadioGroup: radio buttons to choose metric or imperial units
 - RecipeHeader  : card that shows the selected recipe information
 - StatCard      : small card that shows one result (calories, cost...)
 - IngredientRow : one line of the ingredients list
*/

import 'package:flutter/material.dart';
import 'recipe.dart';
import 'recipes.dart';

class MyTextField extends StatelessWidget {
  final Function(String) f; // callback function to return the typed text
  final String hint;

  const MyTextField({required this.hint, required this.f, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300.0,
      child: TextField(
        keyboardType: TextInputType.number,
        style: const TextStyle(fontSize: 18.0),
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: 'Number of servings',
          hintText: hint,
          prefixIcon: const Icon(Icons.people),
        ),
        onChanged: (text) {
          f(text); // call the callback function
        },
      ),
    );
  }
}

class RecipeDropdown extends StatefulWidget {
  const RecipeDropdown({required this.updateRecipe, super.key});

  // callback function to return the selected recipe to the home page
  final Function(Recipe) updateRecipe;

  @override
  State<RecipeDropdown> createState() => _RecipeDropdownState();
}

class _RecipeDropdownState extends State<RecipeDropdown> {
  @override
  Widget build(BuildContext context) {
    return DropdownMenu<Recipe>(
      width: 300.0,
      label: const Text('Recipe'),
      leadingIcon: const Icon(Icons.restaurant_menu),
      initialSelection: recipes[0], // first recipe to be displayed
      onSelected: (Recipe? recipe) {
        setState(() {
          if (recipe != null) {
            widget.updateRecipe(recipe); // use widget to access widget fields
          }
        });
      },
      // the list map function converts the list of recipes to a list of entries
      dropdownMenuEntries: recipes.map<DropdownMenuEntry<Recipe>>((Recipe r) {
        return DropdownMenuEntry<Recipe>(value: r, label: r.toString());
      }).toList(),
    );
  }
}

class UnitRadioGroup extends StatefulWidget {
  const UnitRadioGroup(
      {required this.metric, required this.updateUnits, super.key});

  final bool metric; // the currently selected unit system
  final Function(bool) updateUnits; // callback to return the selection

  @override
  State<UnitRadioGroup> createState() => _UnitRadioGroupState();
}

class _UnitRadioGroupState extends State<UnitRadioGroup> {
  @override
  Widget build(BuildContext context) {
    // the radio group is placed in a row to arrange the buttons horizontally
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('Units', style: TextStyle(fontSize: 18.0)),
      Radio<bool>(
        value: true,
        groupValue: widget.metric, // both radio buttons share the same group value
        onChanged: (val) {
          setState(() {
            widget.updateUnits(val as bool);
          });
        },
      ),
      const Text('Metric', style: TextStyle(fontSize: 18.0)),
      Radio<bool>(
        value: false,
        groupValue: widget.metric,
        onChanged: (val) {
          setState(() {
            widget.updateUnits(val as bool);
          });
        },
      ),
      const Text('Imperial', style: TextStyle(fontSize: 18.0)),
    ]);
  }
}

class RecipeHeader extends StatelessWidget {
  final RecipePlan plan;

  const RecipeHeader({required this.plan, super.key});

  @override
  Widget build(BuildContext context) {
    Recipe recipe = plan.recipe;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.deepOrange.shade50,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Row(children: [
        Text(recipe.emoji, style: const TextStyle(fontSize: 56.0)),
        const SizedBox(width: 16.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(recipe.name,
                  style: const TextStyle(
                      fontSize: 22.0, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4.0),
              Text('${recipe.category} • ${recipe.difficulty}',
                  style: const TextStyle(fontSize: 16.0, color: Colors.black54)),
              const SizedBox(height: 4.0),
              Row(children: [
                const Icon(Icons.timer, size: 18.0, color: Colors.deepOrange),
                Text(' ${plan.estimatedMinutes} min   '),
                const Icon(Icons.people, size: 18.0, color: Colors.deepOrange),
                Text(' ${plan.servings} servings'),
              ]),
            ],
          ),
        ),
      ]),
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const StatCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color,
      super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(4.0),
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(children: [
        Icon(icon, color: color),
        const SizedBox(height: 4.0),
        Text(value,
            style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 13.0, color: Colors.black54)),
      ]),
    );
  }
}

class IngredientRow extends StatelessWidget {
  final String name;
  final String quantity;
  final bool reduced; // true when the healthy mode reduced this ingredient

  const IngredientRow(
      {required this.name,
      required this.quantity,
      required this.reduced,
      super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(children: [
        const Icon(Icons.check_circle_outline,
            size: 20.0, color: Colors.deepOrange),
        const SizedBox(width: 10.0),
        Expanded(child: Text(name, style: const TextStyle(fontSize: 16.0))),
        if (reduced)
          const Text('-25%  ',
              style: TextStyle(fontSize: 12.0, color: Colors.green)),
        Text(quantity,
            style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}
