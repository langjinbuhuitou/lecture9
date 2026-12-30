import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lecture9/main.dart';

Future<void> _openForestDetail(WidgetTester tester) async {
  await tester.tap(find.text('林间散步'));
  await tester.pump();
  await tester.pumpAndSettle();
  expect(find.byType(DetailPage), findsOneWidget);
}

void main() {
  testWidgets('长按收藏会触发可观察的 AnimatedContainer 动画', (tester) async {
    await tester.pumpWidget(const MainApp());

    final containerFinder = find.byKey(
      const ValueKey<String>('animated-forest'),
    );
    final before = tester.widget<AnimatedContainer>(containerFinder);
    expect(before.duration, const Duration(milliseconds: 650));
    expect(before.curve, Curves.easeInOutCubic);
    expect(find.textContaining('已收藏 · 再次长按取消 · ID: forest'), findsNothing);

    await tester.longPress(find.text('林间散步'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 325));
    await tester.pumpAndSettle();

    final after = tester.widget<AnimatedContainer>(containerFinder);
    expect(
      after.padding,
      before.padding == null ? isNotNull : isNot(before.padding),
    );
    expect(find.textContaining('已收藏 · 再次长按取消 · ID: forest'), findsOneWidget);
  });

  testWidgets('列表与详情使用同一唯一 Hero tag，进入渐显完成后可正常释放', (tester) async {
    await tester.pumpWidget(const MainApp());

    final listHero = tester.widget<Hero>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('animated-forest')),
        matching: find.byType(Hero),
      ),
    );
    expect(listHero.tag, 'collection-cover-forest');

    await _openForestDetail(tester);

    final detailHero = tester.widget<Hero>(
      find.descendant(of: find.byType(DetailPage), matching: find.byType(Hero)),
    );
    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(DetailPage),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(detailHero.tag, listHero.tag);
    expect(fade.opacity.value, 1);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(DetailPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('模拟断网会显示页内错误条，重试后恢复成功', (tester) async {
    await tester.pumpWidget(const MainApp());
    await _openForestDetail(tester);

    final simulateButton = find.byKey(const Key('simulate-network-button'));
    await tester.ensureVisible(simulateButton);
    await tester.tap(simulateButton);
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.byKey(const Key('load-error-banner')), findsOneWidget);
    expect(find.textContaining('异常已捕获'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    final retryButton = find.byKey(const Key('retry-load-button'));
    await tester.ensureVisible(retryButton);
    await tester.tap(retryButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    expect(find.byKey(const Key('load-success-banner')), findsOneWidget);
    expect(find.textContaining('重试后页面已恢复'), findsOneWidget);
    expect(find.byKey(const Key('load-error-banner')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
