import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/meal_model.dart';
import '../widgets/meal_card.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Meal>('favorites').listenable(),
      builder: (context, Box<Meal> box, _) {
        final meals = box.values.toList();
        final keys = box.keys.toList();

        if (meals.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.favorite_border,
                  size: 80,
                  color: Colors.pink.shade200,
                ),
                const SizedBox(height: 16),
                Text(
                  'Belum ada makanan favorit 💕',
                  style: TextStyle(
                    color: Colors.pink.shade300,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: meals.length,
          itemBuilder: (context, index) {
            return MealCard(
              meal: meals[index],
              showRemoveButton: true,
              hiveKey: keys[index],
            );
          },
        );
      },
    );
  }
}