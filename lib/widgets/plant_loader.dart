import 'package:flutter/material.dart';

class PlantLoader extends StatefulWidget {
  const PlantLoader({super.key});

  @override
  State<PlantLoader> createState() => _PlantLoaderState();
}

class _PlantLoaderState extends State<PlantLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _scaleAnimation,
            child: const Icon(
              Icons.grass, // Using grass icon as a simple plant representation
              color: Color(0xFF2E7D32),
              size: 48,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Growing...",
            style: TextStyle(
              color: Color(0xFF2E7D32),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
