import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/main.dart';
import 'package:recipe_app/recipe.dart';
import 'package:recipe_app/recipes.dart';

void main() {
  test('Doubling the servings doubles the ingredients', () {
    RecipePlan plan = RecipePlan(recipes[0]); // Hummus, 4 servings
    plan.servings = 8;
    expect(plan.scaleFactor, 2);
    expect(plan.scaledQuantity(plan.recipe.ingredients[0]), 800);
  });

  test('Healthy mode reduces fat and sugar only', () {
    RecipePlan plan = RecipePlan(recipes[0]);
    double before = plan.totalCalories;
    plan.healthy = true;
    expect(plan.totalCalories, lessThan(before));
    expect(plan.caloriesSaved, closeTo(before - plan.totalCalories, 0.001));
    expect(plan.scaledQuantity(plan.recipe.ingredients[0]), 400); // chickpeas
  });

  test('Invalid servings throw an exception', () {
    RecipePlan plan = RecipePlan(recipes[0]);
    expect(() => plan.servings = 0, throwsException);
    expect(() => plan.servings = 51, throwsException);
  });

  test('Imperial units convert grams to ounces', () {
    RecipePlan plan = RecipePlan(recipes[0]);
    plan.metric = false;
    expect(plan.displayQuantity(plan.recipe.ingredients[0]), '14 oz');
  });

  testWidgets('App starts and shows the first recipe', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Smart Recipe Planner'), findsOneWidget);
    expect(find.text('Hummus'), findsOneWidget);
  });
}
