import 'package:flutter/material.dart';
import 'dart:async';

class AutoCarousel extends StatefulWidget {
  final double height;
  final List<Widget> children;

  const AutoCarousel({
    super.key,
    required this.height,
    required this.children,
  });

  @override
  State<AutoCarousel> createState() => _AutoCarouselState();
}

class _AutoCarouselState extends State<AutoCarousel> {
  late final PageController _pageController;
  Timer? _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.82);
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || widget.children.length < 2) return;

      final nextIndex = (_currentIndex + 1) % widget.children.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: widget.children.length,
        onPageChanged: (index) => _currentIndex = index,
        itemBuilder: (context, index) => widget.children[index],
      ),
    );
  }
}