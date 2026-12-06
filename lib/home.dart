/*
home.dart
The only page of the application.
 - The user selects a recipe from a dropdown menu.
 - The user types the number of servings and presses Calculate.
 - The user chooses metric or imperial units from a radio group.
 - The user can turn on the healthy mode using a checkbox.
The page then shows the scaled ingredients, total calories, calories per
serving, total cost, cost per serving and the estimated cooking time.
*/

import 'package:flutter/material.dart';
import 'recipe.dart';
import 'recipes.dart';
import 'widgets.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  RecipePlan plan = RecipePlan(recipes[0]); // first recipe to be displayed
  String _servingsText = ''; // text typed in the servings text field
  String _message = '';
  bool _isError = false;

  void updateRecipe(Recipe recipe) {
    // called by the dropdown when the user selects a new recipe
    setState(() {
      RecipePlan newPlan = RecipePlan(recipe);
      newPlan.metric = plan.metric; // keep the user's choices
      newPlan.healthy = plan.healthy;
      plan = newPlan;
      _applyServings();
    });
  }

  void updateServingsText(String text) {
    // called by the text field every time the text changes
    _servingsText = text;
  }

  void updateUnits(bool metric) {
    // called by the radio group
    setState(() {
      plan.metric = metric;
    });
  }

  void calculate() {
    // called when the Calculate button is pressed
    setState(() {
      _applyServings();
    });
  }

  void _applyServings() {
    if (_servingsText.trim() == '') {
      plan.servings = plan.recipe.baseServings;
      _message = 'Original recipe: ${plan.recipe.baseServings} servings';
      _isError = false;
      return;
    }
    try {
      // int.parse throws a FormatException if the text is not a number
      // the servings setter throws an Exception if the number is out of range
      plan.servings = int.parse(_servingsText.trim());
      _message = 'Recipe scaled to ${plan.servings} servings';
      _isError = false;
    } on FormatException {
      _message = 'Please enter a whole number';
      _isError = true;
    } catch (e) {
      _message = e.toString().replaceFirst('Exception: ', '');
      _isError = true;
    }
  }

  Color _levelColor() {
    if (plan.mealLevel == 'Light') return Colors.green;
    if (plan.mealLevel == 'Balanced') return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Recipe Planner'),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          RecipeHeader(plan: plan),
          const SizedBox(height: 20.0),
          RecipeDropdown(updateRecipe: updateRecipe),
          const SizedBox(height: 16.0),
          MyTextField(
              f: updateServingsText,
              hint: 'Default: ${plan.recipe.baseServings}'),
          const SizedBox(height: 8.0),
          UnitRadioGroup(metric: plan.metric, updateUnits: updateUnits),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Healthy mode (-25% fat & sugar)',
                style: TextStyle(fontSize: 16.0)),
            Checkbox(
                value: plan.healthy,
                onChanged: (bool? value) {
                  setState(() {
                    plan.healthy = value as bool;
                  });
                }),
          ]),
          ElevatedButton.icon(
            onPressed: () {
              calculate();
            },
            icon: const Icon(Icons.calculate),
            label: const Text('Calculate', style: TextStyle(fontSize: 20.0)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 32.0, vertical: 12.0),
            ),
          ),
          const SizedBox(height: 10.0),
          Text(_message,
              style: TextStyle(
                  fontSize: 16.0,
                  color: _isError ? Colors.red : Colors.black54)),
          const SizedBox(height: 10.0),
          Row(children: [
            Expanded(
                child: StatCard(
                    icon: Icons.local_fire_department,
                    label: 'Total calories',
                    value: '${plan.totalCalories.toStringAsFixed(0)} kcal',
                    color: Colors.deepOrange)),
            Expanded(
                child: StatCard(
                    icon: Icons.person,
                    label: 'Per serving',
                    value: '${plan.caloriesPerServing.toStringAsFixed(0)} kcal',
                    color: _levelColor())),
          ]),
          Row(children: [
            Expanded(
                child: StatCard(
                    icon: Icons.shopping_cart,
                    label: 'Total cost',
                    value: '\$${plan.totalCost.toStringAsFixed(2)}',
                    color: Colors.blue)),
            Expanded(
                child: StatCard(
                    icon: Icons.attach_money,
                    label: 'Cost per serving',
                    value: '\$${plan.costPerServing.toStringAsFixed(2)}',
                    color: Colors.teal)),
          ]),
          const SizedBox(height: 8.0),
          Text('Meal type: ${plan.mealLevel}',
              style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  color: _levelColor())),
          if (plan.healthy)
            Text(
                'Healthy mode saves ${plan.caloriesSaved.toStringAsFixed(0)} kcal',
                style: const TextStyle(fontSize: 16.0, color: Colors.green)),
          const SizedBox(height: 16.0),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Ingredients',
                style: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold)),
          ),
          const Divider(),
          // build one IngredientRow for every ingredient of the recipe
          Column(
            children: plan.recipe.ingredients.map<Widget>((Ingredient item) {
              return IngredientRow(
                  name: item.name,
                  quantity: plan.displayQuantity(item),
                  reduced: plan.isReduced(item));
            }).toList(),
          ),
        ]),
      ),
    );
  }
}
