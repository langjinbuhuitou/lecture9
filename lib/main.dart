import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

void main() {
  // 用同一个 Zone 启动应用，捕获未被业务代码处理的同步、异步异常。
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();

      // 捕获 Flutter 框架构建、布局、绘制等阶段上报的异常，避免静默失败。
      FlutterError.onError = (details) {
        debugPrint('FlutterError 全局异常已捕获：${details.exceptionAsString()}');
        debugPrintStack(stackTrace: details.stack, label: 'FlutterError 堆栈');
      };

      // 捕获引擎投递到平台线程、但未进入 FlutterError 的异步异常。
      PlatformDispatcher.instance.onError = (error, stackTrace) {
        debugPrint('PlatformDispatcher 全局异常已捕获：$error');
        debugPrintStack(stackTrace: stackTrace, label: '平台异常堆栈');
        return true;
      };

      runApp(const MainApp());
    },
    (error, stackTrace) {
      // 捕获当前 Zone 内其他未处理异常；日志是定位断网之外意外故障的最后兜底。
      debugPrint('runZonedGuarded 全局异常已捕获：$error');
      debugPrintStack(stackTrace: stackTrace, label: 'Zone 异常堆栈');
    },
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '课堂作业 9 · animate_debug',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF315B7D)),
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
        useMaterial3: true,
      ),
      home: const FavoriteListPage(),
    );
  }
}

class CollectionItem {
  const CollectionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color color;
}

const _items = <CollectionItem>[
  CollectionItem(
    id: 'forest',
    title: '林间散步',
    subtitle: '听见风吹过树叶的声音',
    description: '沿着安静的步道慢慢前行，记录光线穿过枝叶时留下的变化。',
    icon: Icons.forest,
    color: Color(0xFF39735A),
  ),
  CollectionItem(
    id: 'seaside',
    title: '海边来信',
    subtitle: '把潮汐和晚霞收进信封',
    description: '傍晚的海岸适合发呆，也适合给远方的朋友写一封不着急寄出的信。',
    icon: Icons.sailing,
    color: Color(0xFF347CA5),
  ),
  CollectionItem(
    id: 'sunrise',
    title: '山间日出',
    subtitle: '在山顶等待第一束光',
    description: '清晨抵达山顶，看云层渐渐亮起，为新的一天留下一张明亮的封面。',
    icon: Icons.wb_sunny,
    color: Color(0xFFD17932),
  ),
  CollectionItem(
    id: 'city',
    title: '城市夜色',
    subtitle: '灯火照亮回家的路',
    description: '穿过熟悉的街口，观察橱窗、车灯与建筑轮廓组成的夜间风景。',
    icon: Icons.location_city,
    color: Color(0xFF65558F),
  ),
  CollectionItem(
    id: 'garden',
    title: '雨后花园',
    subtitle: '叶尖还留着清澈的水珠',
    description: '雨停以后走进花园，泥土和植物的清新气息让整个下午慢了下来。',
    icon: Icons.local_florist,
    color: Color(0xFF9B5572),
  ),
  CollectionItem(
    id: 'tea',
    title: '冬日暖茶',
    subtitle: '给寒冷的日子一点温度',
    description: '窗外气温很低，屋内的一杯热茶和一本好书足以组成舒适的夜晚。',
    icon: Icons.emoji_food_beverage,
    color: Color(0xFF8B6346),
  ),
];

class FavoriteListPage extends StatefulWidget {
  const FavoriteListPage({super.key});

  @override
  State<FavoriteListPage> createState() => _FavoriteListPageState();
}

class _FavoriteListPageState extends State<FavoriteListPage> {
  // 问题一：列表滚动或收藏状态改变后，滚动位置异常、控制器被重复创建。
  // 现象：若在 build/itemBuilder 中 new ScrollController，滚动和 setState 会反复执行
  // 构造逻辑，可能丢失滚动位置，旧对象也无法随页面统一释放。
  // 工具：用 Flutter Inspector 观察 Widget 重建，并在构造、dispose 处用 debugPrint
  // 对照生命周期，可发现 itemBuilder 的调用次数远多于页面创建次数。
  // 原因：itemBuilder 只负责构建单个可见列表项，不应拥有整份列表的滚动资源。
  // 修复：将控制器提升到列表 State，initState 只创建一次，dispose 统一释放。
  late final ScrollController _scrollController;
  final Set<String> _favoriteIds = <String>{};

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (!_favoriteIds.remove(id)) {
        _favoriteIds.add(id);
      }
    });
  }

  void _openDetail(CollectionItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => DetailPage(item: item)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('课堂作业 9 · animate_debug')),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE4EDF4),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '隐式动画',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text('长按卡片切换收藏，颜色、留白和圆角会在 650ms 内平滑变化。'),
                  SizedBox(height: 10),
                  Text(
                    'Hero 转场',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text('点击卡片进入详情，封面按唯一 ID 配对转场，详情内容同步渐显。'),
                ],
              ),
            ),
            Expanded(
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    final isFavorite = _favoriteIds.contains(item.id);

                    return AnimatedContainer(
                      key: ValueKey<String>('animated-${item.id}'),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.easeInOutCubic,
                      margin: EdgeInsets.symmetric(
                        horizontal: isFavorite ? 0 : 8,
                        vertical: isFavorite ? 9 : 5,
                      ),
                      padding: EdgeInsets.all(isFavorite ? 12 : 8),
                      decoration: BoxDecoration(
                        color: isFavorite
                            ? item.color.withValues(alpha: 0.16)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(
                          isFavorite ? 22 : 14,
                        ),
                        border: Border.all(
                          color: isFavorite
                              ? item.color
                              : const Color(0xFFD8DEE3),
                          width: isFavorite ? 2 : 1,
                        ),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _openDetail(item),
                          onLongPress: () => _toggleFavorite(item.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 6,
                            ),
                            child: Row(
                              children: [
                                Hero(
                                  tag: 'collection-cover-${item.id}',
                                  child: CoverArt(
                                    item: item,
                                    size: isFavorite ? 70 : 62,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(item.subtitle),
                                      const SizedBox(height: 6),
                                      Text(
                                        isFavorite
                                            ? '已收藏 · 再次长按取消 · ID: ${item.id}'
                                            : '长按收藏 · 点击查看详情 · ID: ${item.id}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isFavorite
                                              ? item.color
                                              : Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeOut,
                                  opacity: isFavorite ? 1 : 0.4,
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: isFavorite
                                        ? item.color
                                        : Colors.black45,
                                    size: isFavorite ? 30 : 26,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CoverArt extends StatelessWidget {
  const CoverArt({super.key, required this.item, this.size});

  final CollectionItem item;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [item.color.withValues(alpha: 0.72), item.color],
        ),
        borderRadius: BorderRadius.circular(size == null ? 22 : 16),
      ),
      alignment: Alignment.center,
      child: Icon(item.icon, color: Colors.white, size: size == null ? 92 : 34),
    );
  }
}

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.item});

  final CollectionItem item;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _entryAnimation;

  bool _isLoading = false;
  bool _shouldFailNext = true;
  bool _loadSucceeded = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _entryAnimation = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutCubic,
    );
    _entryController.forward();
  }

  @override
  void dispose() {
    // Ticker 和动画控制器都由 State 持有，离开详情页时必须主动释放。
    _entryController.dispose();
    super.dispose();
  }

  Future<void> _simulateLoad() async {
    if (_isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _loadSucceeded = false;
    });

    // 问题二：断网后的异步异常被忽略，界面没有反馈，用户只能反复点击。
    // 现象：加载指示一直存在，或者按钮看似无效，也看不到失败原因和恢复入口。
    // 工具：用按钮注入一次可控的 Future 异常，通过 Flutter Debugger 和 debugPrint
    // 跟踪 await 之后的 catch、finally，确认错误确实进入了状态恢复流程。
    // 原因：Future 异常不会自动变成 UI；只捕获却不保存错误状态，同样会静默失败。
    // 修复：try/catch/finally 分别维护成功、错误和加载状态，页面内错误条提供重试；
    // main 中的 FlutterError、PlatformDispatcher、runZonedGuarded 只作为未处理异常兜底。
    try {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (_shouldFailNext) {
        throw Exception('模拟断网：详情服务暂时不可达');
      }

      if (!mounted) {
        return;
      }
      setState(() => _loadSucceeded = true);
    } catch (error, stackTrace) {
      debugPrint('详情异步异常已捕获：$error');
      debugPrintStack(stackTrace: stackTrace, label: '详情加载堆栈');
      if (!mounted) {
        return;
      }
      setState(() {
        // 第一次模拟失败，点击重试后走成功分支，便于完整验证恢复过程。
        _shouldFailNext = false;
        _errorMessage = '网络连接失败（模拟断网），请检查网络后重试。';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Scaffold(
      appBar: AppBar(title: Text(item.title)),
      body: FadeTransition(
        opacity: _entryAnimation,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Hero(
                  // 与列表使用同一个唯一 ID 生成规则，避免不同项目串接 Hero。
                  tag: 'collection-cover-${item.id}',
                  child: SizedBox(
                    height: 210,
                    width: double.infinity,
                    child: CoverArt(item: item),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '唯一 ID：${item.id} · Hero 转场 · 控制器进入渐显',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 16),
                Text(item.description, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 12),
                const Text(
                  'AnimationController 在 initState 启动，离开本页时由 dispose 释放。',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const Key('simulate-network-button'),
                  onPressed: _isLoading ? null : _simulateLoad,
                  icon: const Icon(Icons.cloud_off),
                  label: Text(_isLoading ? '正在加载…' : '模拟断网加载'),
                ),
                const SizedBox(height: 12),
                if (_isLoading) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  const Text('正在请求详情数据，请稍候。'),
                ],
                if (_errorMessage != null)
                  Container(
                    key: const Key('load-error-banner'),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      border: Border.all(color: const Color(0xFFC85B5B)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Color(0xFFA73535),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '异常已捕获：$_errorMessage',
                            style: const TextStyle(color: Color(0xFF852B2B)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          key: const Key('retry-load-button'),
                          onPressed: _isLoading ? null : _simulateLoad,
                          child: const Text('重试'),
                        ),
                      ],
                    ),
                  ),
                if (_loadSucceeded)
                  Container(
                    key: const Key('load-success-banner'),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F4EA),
                      border: Border.all(color: const Color(0xFF4C8A61)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Color(0xFF326B46),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '加载成功：异常已捕获，重试后页面已恢复。',
                            style: TextStyle(color: Color(0xFF285B3B)),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
