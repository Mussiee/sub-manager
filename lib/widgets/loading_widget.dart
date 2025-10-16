import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class LoadingWidget extends StatelessWidget {
  final double? height;
  final double? width;
  final Color? backgroundColor;

  const LoadingWidget({
    super.key,
    this.height = 100,
    this.width = 100,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints.expand(),
      color: backgroundColor ?? Colors.grey[300],
      child: Center(
        child: Lottie.asset(
          'assets/animations/loading.json',
          reverse: true,
          repeat: true,
          height: height,
          width: width,
        ),
      ),
    );
  }
}

// Loading overlay for async operations
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black54,
            child: Center(
              child: Lottie.asset(
                'assets/animations/loading.json',
                reverse: true,
                repeat: true,
                height: 100,
                width: 100,
              ),
            ),
          ),
      ],
    );
  }
}

