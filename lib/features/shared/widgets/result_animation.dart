import 'package:flutter/material.dart';
import 'package:flutter_dic/core/utils/dimensions.dart';
import 'package:lottie/lottie.dart';

/// Plays a one-shot celebration that matches how well a test went.
///
/// The tiers mirror the result titles: 90%+ trophy with confetti, 70%+
/// stars, 50%+ check mark, anything lower an encouraging "keep growing"
/// animation. It holds on its last frame once finished.
class ResultAnimation extends StatelessWidget {
  /// Score as a percentage between 0 and 100.
  final double percentage;

  const ResultAnimation({super.key, required this.percentage});

  static const String _directory = 'assets/animations';

  String get _asset => switch (percentage) {
    >= 90 => '$_directory/result_excellent.json',
    >= 70 => '$_directory/result_great.json',
    >= 50 => '$_directory/result_good.json',
    _ => '$_directory/result_keep_trying.json',
  };

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Lottie.asset(
      _asset,
      width: Dimensions.itemHeight160,
      height: Dimensions.itemHeight160,
      repeat: false,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    ),
  );
}
