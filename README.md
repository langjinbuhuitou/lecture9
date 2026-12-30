# 课堂作业9：animate_debug（动画、调试与质量）

- 课程：移动应用开发
- 学号：20251060075　姓名：林金豪
- 对应实践指南：第9课（第11周）动画、调试与质量

## 一、运行方式

```bash
flutter pub get
flutter run -d windows
flutter build windows --release
```

可执行文件：`build/windows/x64/runner/Release/lecture9.exe`。

## 二、完成的要求

1. 动画
   - 收藏列表 6 项，每项有唯一 id。长按切换收藏，用 `AnimatedContainer`（650ms，`Curves.easeInOut`）改变颜色和尺寸，同时用 `AnimatedOpacity` 控制收藏图标的显隐。
   - 点击列表进入详情页，列表与详情用 `collection-cover-<id>` 配对 `Hero`，封面连续转场。
   - 详情页用 `AnimationController` + `SingleTickerProviderStateMixin` + `CurvedAnimation` + `FadeTransition` 做进入渐显，`initState` 中 `forward()`，`dispose` 中释放控制器。
2. 两处问题的定位与修复（四段式写在下面第三节）
3. `flutter analyze` 清零

## 三、问题定位报告

### 问题一：列表滚动与重建

- 现象：如果把 `ScrollController` 写在 `build` 或 `itemBuilder` 里，滚动或收藏触发 `setState` 时会反复创建控制器，滚动位置可能丢失，旧控制器也没有地方统一释放。
- 工具：State 生命周期代码走查、列表交互测试、`flutter analyze`。
- 原因：`itemBuilder` 只负责构建可见的列表项，会随滚动和重建反复执行，不适合持有整份列表的滚动资源。
- 修复：把控制器提升为列表 State 的 `late final` 成员，在 `initState` 只创建一次，在 `dispose` 统一释放，滚动条和 `ListView` 共用同一个控制器。

### 问题二：断网与异常静默

- 现象：异步请求失败后如果只 `catch` 不打日志也不改状态，界面会一直停在加载中，看起来像按钮没反应，用户既看不到原因也没有重试入口。
- 工具：详情页放了一个“模拟断网加载”按钮注入一次可控的 Future 异常，用 `debugPrint` / `debugPrintStack` 观察异常和堆栈，再点重试验证恢复。
- 原因：Future 的异常不会自动变成界面状态，捕获了却不保存错误状态，仍然是静默失败。
- 修复：详情页用 `try/catch/finally` 管理加载、错误、成功三种状态，错误时显示明确的错误条和“重试”按钮，重试走成功分支；`main` 里同时设置 `FlutterError.onError`、`PlatformDispatcher.instance.onError` 和 `runZonedGuarded` 兜住其他未处理异常。

## 四、目录结构

```
lib/main.dart          # 列表页、详情页、动画、异常处理
test/widget_test.dart  # 隐式动画、Hero/渐显销毁、断网重试三组测试
docs/screenshots/      # 运行截图
```

## 五、运行截图

长按第一项后的隐式动画与收藏状态：

![隐式动画](docs/screenshots/09-01-implicit-animation.png)

模拟断网后的错误条和重试入口：

![异常捕获](docs/screenshots/09-02-error-capture.png)

点击重试后恢复成功：

![重试成功](docs/screenshots/09-03-retry-success.png)

四个项目 `flutter analyze` 全部为 No issues found：

![静态检查](docs/screenshots/09-04-analyze-all.png)

## 六、验证结果

- `flutter analyze`：No issues found（四个项目统一复核）
- `flutter test`：3 组测试通过（隐式动画、Hero/渐显与控制器释放、断网重试）
- 手工验证：长按切换收藏动画正常；点击进入详情 Hero 与渐显正常；断网提示可见且重试成功。

## 七、AI 使用说明

使用 TraeCode AI 辅助编写动画、Hero 转场、异常处理代码和三组测试。两处问题的现象、工具、原因、修复结论均为本机实际排查与操作得到，截图也是真实的完整屏幕截图。
