/*
recipe.dart
Contains the model classes and the calculation logic of the application.

 - FoodItem   : super class that holds a name (shared by Ingredient and Recipe).
 - Ingredient : one ingredient of a recipe (amount, unit, calories and price).
 - Recipe     : a recipe with its ingredients for a base number of servings.
 - RecipePlan : takes a recipe and calculates the scaled ingredients, total
                calories, total cost and cooking time based on the number of
                servings, the selected unit system and the healthy mode.
*/

class FoodItem {
  String name;

  FoodItem(this.name);

  @override
  String toString() {
    return name;
  }
}

class Ingredient extends FoodItem {
  double quantity; // amount needed for the recipe's base servings
  String unit; // 'g' (grams), 'ml' (millilitres) or 'pcs' (pieces)
  double caloriesPerUnit; // calories in 1 gram, 1 ml or 1 piece
  double pricePerUnit; // price in dollars of 1 gram, 1 ml or 1 piece
  bool isFatOrSugar; // reduced when the healthy mode is selected

  Ingredient(String name, this.quantity, this.unit, this.caloriesPerUnit,
      this.pricePerUnit,
      {this.isFatOrSugar = false})
      : super(name); // call parent constructor to set the name
}

class Recipe extends FoodItem {
  String emoji;
  String category;
  String difficulty;
  int baseServings; // number of servings the ingredient amounts are made for
  int minutes; // cooking time for the base servings
  List<Ingredient> ingredients;

  Recipe(String name,
      {required this.emoji,
      required this.category,
      required this.difficulty,
      required this.baseServings,
      required this.minutes,
      required this.ingredients})
      : super(name);

  // toString is used to display the recipe in the dropdown menu
  @override
  String toString() {
    return '$emoji  $name';
  }
}

class RecipePlan {
  static const int maxServings = 50;
  static const double healthyFactor = 0.75; // healthy mode removes 25% fat & sugar
  static const double gramsPerOunce = 28.35;
  static const double mlPerTeaspoon = 5;
  static const double mlPerTablespoon = 15;
  static const double mlPerCup = 240;

  Recipe recipe;
  int _servings; // private, changed only through the servings setter
  bool metric = true; // true: grams & ml, false: ounces, spoons & cups
  bool healthy = false;

  RecipePlan(this.recipe) : _servings = recipe.baseServings;

  // getter for servings
  int get servings => _servings;

  // setter to validate the number of servings
  set servings(int value) {
    if (value < 1 || value > maxServings) {
      throw Exception('Servings must be between 1 and $maxServings');
    }
    _servings = value;
  }

  // how many times bigger (or smaller) the plan is than the original recipe
  double get scaleFactor => _servings / recipe.baseServings;

  // amount of an ingredient after scaling and applying the healthy mode
  double scaledQuantity(Ingredient item, [bool? healthyMode]) {
    bool useHealthy = healthyMode ?? healthy;
    double quantity = item.quantity * scaleFactor;
    if (useHealthy && item.isFatOrSugar) {
      quantity *= healthyFactor;
    }
    return quantity;
  }

  // returns true if the ingredient amount was reduced by the healthy mode
  bool isReduced(Ingredient item) => healthy && item.isFatOrSugar;

  // the text shown next to each ingredient, in the selected unit system
  String displayQuantity(Ingredient item) {
    double quantity = scaledQuantity(item);

    if (item.unit == 'pcs') {
      // you can't buy 1.3 eggs, so round pieces up to the nearest half
      double rounded = (quantity * 2).ceil() / 2;
      return '${_format(rounded)} pcs';
    }
    if (metric) {
      return '${_format(quantity)} ${item.unit}';
    }
    if (item.unit == 'g') {
      return '${_format(quantity / gramsPerOunce)} oz';
    }
    // liquids: choose the most readable kitchen unit
    if (quantity < mlPerTablespoon) {
      return '${_format(quantity / mlPerTeaspoon)} tsp';
    }
    if (quantity < 60) {
      return '${_format(quantity / mlPerTablespoon)} tbsp';
    }
    return '${_format(quantity / mlPerCup)} cups';
  }

  double _caloriesFor(bool healthyMode) {
    double total = 0;
    for (Ingredient item in recipe.ingredients) {
      total += scaledQuantity(item, healthyMode) * item.caloriesPerUnit;
    }
    return total;
  }

  double get totalCalories => _caloriesFor(healthy);

  double get caloriesPerServing => totalCalories / _servings;

  // calories removed by the healthy mode (0 when it is off)
  double get caloriesSaved => healthy ? _caloriesFor(false) - totalCalories : 0;

  double get totalCost {
    double total = 0;
    for (Ingredient item in recipe.ingredients) {
      total += scaledQuantity(item) * item.pricePerUnit;
    }
    return total;
  }

  double get costPerServing => totalCost / _servings;

  // bigger amounts take longer to cook: +30% of the time for every extra batch
  int get estimatedMinutes {
    double extra = scaleFactor > 1 ? (scaleFactor - 1) * 0.3 : 0;
    return (recipe.minutes * (1 + extra)).round();
  }

  // describes how heavy one serving is
  String get mealLevel {
    if (caloriesPerServing < 350) return 'Light';
    if (caloriesPerServing < 650) return 'Balanced';
    return 'Hearty';
  }

  // shows whole numbers without decimals, and small numbers with 1 decimal
  String _format(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value < 10 ? value.toStringAsFixed(1) : value.toStringAsFixed(0);
  }
}
