import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hive/hive.dart';
import '../models/meal_model.dart';
import '../pages/detail_page.dart';

class MealCard extends StatefulWidget {
  final Meal meal;
  final bool showRemoveButton;
  final dynamic hiveKey;

  const MealCard({
    super.key,
    required this.meal,
    this.showRemoveButton = false,
    this.hiveKey,
  });

  @override
  State<MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<MealCard> {
  static const Color _pink = Color(0xFFE91E8C);

  bool _isFavorite() {
    final box = Hive.box<Meal>('favorites');
    return box.values.any((m) => m.idMeal == widget.meal.idMeal);
  }

  void _toggleFavorite() {
    final box = Hive.box<Meal>('favorites');
    final exists = box.values.any((m) => m.idMeal == widget.meal.idMeal);
    if (exists) {
      final key = box.keys.firstWhere(
        (k) => box.get(k)?.idMeal == widget.meal.idMeal,
      );
      box.delete(key);
      _showSnackBar('Dihapus dari favorit');
    } else {
      box.add(widget.meal);
      _showSnackBar('Ditambahkan ke favorit 💕');
    }
    setState(() {});
  }

  void _removeFavorite() {
    final box = Hive.box<Meal>('favorites');
    box.delete(widget.hiveKey);
    _showSnackBar('Dihapus dari favorit');
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: _pink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFav = _isFavorite();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailPage(meal: widget.meal),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              // Thumbnail
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.withOpacity(0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: widget.meal.strMealThumb,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      width: 70,
                      height: 70,
                      color: const Color(0xFFFCE4EC),
                      child: const Icon(Icons.image, color: Color(0xFFF48FB1)),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      width: 70,
                      height: 70,
                      color: const Color(0xFFFCE4EC),
                      child: const Icon(Icons.broken_image, color: Color(0xFFF48FB1)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.meal.strMeal,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF2D2D2D),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 12,
                          color: Color(0xFFF06292),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          widget.showRemoveButton
                              ? '${widget.meal.strCategory} • ${widget.meal.strArea}'
                              : widget.meal.strArea,
                          style: const TextStyle(
                            color: Color(0xFFF06292),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Tombol
              widget.showRemoveButton
                  ? IconButton(
                      icon: const Icon(Icons.remove_circle, color: Color(0xFFE91E8C)),
                      onPressed: _removeFavorite,
                      tooltip: 'Hapus dari favorit',
                    )
                  : IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? const Color(0xFFE91E8C) : Colors.pink.shade200,
                      ),
                      onPressed: _toggleFavorite,
                      tooltip: isFav ? 'Hapus favorit' : 'Tambah favorit',
                    ),
            ],
          ),
        ),
      ),
    );
  }
}