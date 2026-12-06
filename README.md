# Smart Recipe Planner

CSCI410 Mobile Application – Project 1 (Flutter, single page, no database)

Smart Recipe Planner helps you cook any recipe for any number of people.
Pick a recipe, type how many servings you need, and the app recalculates
every ingredient, the calories, the cost and the cooking time.

## Features

- **Recipe selection**: 6 recipes (Hummus, Fattoush, Chicken Shawarma, Pancakes,
  Spaghetti Bolognese, Chocolate Chip Cookies) in a dropdown menu.
- **Serving scaler**: enter 1–50 servings; all ingredient amounts are scaled.
  Pieces (eggs, tomatoes...) are rounded up to the nearest half.
- **Unit converter**: switch between metric (g, ml) and imperial
  (oz, tsp, tbsp, cups) with radio buttons.
- **Healthy mode**: a checkbox reduces fat and sugar ingredients by 25% and shows
  how many calories you save.
- **Nutrition & cost**: total calories, calories per serving, total cost and
  cost per serving, plus a meal type (Light / Balanced / Hearty).
- **Cooking time estimate**: bigger batches take longer.
- **Input validation**: wrong input (letters, 0, more than 50) shows an error
  message instead of crashing (try-catch + validated setter).

## Project structure

| File | Content |
|------|---------|
| `lib/main.dart` | Starts the app (`MaterialApp`) |
| `lib/home.dart` | The only page (`StatefulWidget`) – layout and user actions |
| `lib/recipe.dart` | Classes `FoodItem`, `Ingredient`, `Recipe`, `RecipePlan` (all calculations) |
| `lib/recipes.dart` | The list of recipes (no database) |
| `lib/widgets.dart` | Custom widgets: `MyTextField`, `RecipeDropdown`, `UnitRadioGroup`, `RecipeHeader`, `StatCard`, `IngredientRow` |
| `test/widget_test.dart` | Unit tests for the calculation logic + a widget test |

## Course concepts used

- Dart OOP: classes, inheritance (`extends`, `super`), private fields with getter/setter
  validation, `toString`, named and optional parameters, static constants
- Lists, `map`, loops, exceptions (`throw`, `try` / `on` / `catch`)
- Stateless and Stateful widgets, `setState`, callback functions
- `TextField`, `ElevatedButton`, `DropdownMenu`, `Radio`, `Checkbox`
- `Scaffold`, `AppBar`, `Column`, `Row`, `SizedBox`, `Container`, `Expanded`

## How to run

```bash
flutter create --project-name recipe_app .   # first time only: adds android/ios folders
flutter pub get
flutter run
flutter test
```
