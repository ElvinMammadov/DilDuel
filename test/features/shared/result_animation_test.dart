import 'package:flutter/material.dart';
import 'package:flutter_dic/features/shared/widgets/result_animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

void main() {
  const List<(double, String)> cases = <(double, String)>[
    (100, 'result_excellent'),
    (90, 'result_excellent'),
    (89.9, 'result_great'),
    (70, 'result_great'),
    (69.9, 'result_good'),
    (50, 'result_good'),
    (49.9, 'result_keep_trying'),
    (0, 'result_keep_trying'),
  ];

  for (final (double percentage, String asset) in cases) {
    testWidgets('$percentage% plays $asset', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(home: ResultAnimation(percentage: percentage)),
      );
      await tester.pump();

      final LottieBuilder lottie = tester.widget<LottieBuilder>(
        find.byType(LottieBuilder),
      );
      final AssetLottie provider = lottie.lottie as AssetLottie;
      expect(provider.assetName, endsWith('$asset.json'));
    });
  }
}
