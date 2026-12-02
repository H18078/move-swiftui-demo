# Move — SwiftUI 三屏 Demo

[![Build](https://github.com/H18078/move-swiftui-demo/actions/workflows/build.yml/badge.svg)](https://github.com/H18078/move-swiftui-demo/actions/workflows/build.yml)

对应设计稿的三屏还原：**行程首页 / 会话列表 / 会话详情**。纯 SwiftUI，无第三方依赖，
最低 iOS 17；在 iOS 26 上自动切换成原生 Liquid Glass。

> 本工程由脚本生成。生成环境没有 macOS，所以 **UI 层没有在 Xcode 里编译过**；模型层
> （`Models/`）已用 Swift 5.9 编译器单独编译通过，全部文件做过一轮人工 API 审查。
> 代码按 iOS 17 SDK 编写，若报错通常集中在两处：`DesignSystem/GlassSurface.swift` 的
> iOS 26 分支，以及 `Screens/HomeView.swift` 里 `Text` 内嵌图片的写法。见文末「排查」。

---

## 一、怎么跑起来

### 方式 A：拖进现有工程（最稳，不依赖任何工具）

1. Xcode → File → New → Project → iOS App，命名 `MoveDemo`，Interface 选 **SwiftUI**，语言 Swift。
2. 删掉模板生成的 `ContentView.swift`。
3. 把本仓库里的 `MoveDemo/MoveDemo` 整个文件夹拖进工程导航栏，勾选 **Copy items if needed**
   和 **Create groups**。
4. 确认 `MoveDemo/Resources/Assets.xcassets` 已经进入 Build Phases → Copy Bundle Resources（通常自动加入）。
5. 运行。

### 方式 B：XcodeGen

```bash
brew install xcodegen
cd MoveDemo
xcodegen generate
open MoveDemo.xcodeproj
```

`project.yml` 里已经把 deployment target 设成 17.0、包名设成 `com.example.MoveDemo`，按需修改。

### 重新生成占位图（可选）

```bash
python3 Tools/make_assets.py
```

只用标准库（zlib），不需要 Pillow。想换图就直接替换 `Assets.xcassets` 里对应的 `.imageset`。

---

## 二、目录结构

```
MoveDemo/
├── project.yml                   # XcodeGen 工程描述
├── Tools/make_assets.py          # 占位图生成脚本（纯标准库）
└── MoveDemo/
    ├── MoveDemoApp.swift         # 入口
    ├── RootView.swift            # NavigationStack 路由：首页 → 列表 → 详情
    ├── DesignSystem/
    │   ├── Theme.swift           # 颜色 / 画布背景
    │   ├── GlassSurface.swift    # 玻璃材质（iOS 26 原生 + iOS 17 近似）+ 圆形按钮
    │   ├── SoftShadow.swift      # 三层柔和投影
    │   └── BrandMarks.swift      # move 字标 / 头像 / 头像叠组
    ├── Models/
    │   ├── Models.swift          # Booking / ChatPreview / Message
    │   └── SampleData.swift      # 假数据（文案沿用设计稿）
    ├── Components/
    │   ├── BookingCard.swift     # 行程卡片
    │   ├── ChatRow.swift         # 会话行
    │   ├── MessageBubble.swift   # 气泡 + 多图 + “+N”
    │   └── ComposerBar.swift     # 底部输入条
    ├── Screens/
    │   ├── HomeView.swift        # 屏 1
    │   ├── ChatListView.swift    # 屏 2
    │   └── ThreadView.swift      # 屏 3
    └── Resources/Assets.xcassets # 占位图（脚本生成）
```

---

## 三、设计稿元素 → 实现

| 设计稿元素 | 实现位置 | 做法 |
|---|---|---|
| 圆形玻璃按钮、玻璃输入条 | `GlassSurface.swift` | iOS 26 `.glassEffect`；低版本 `ultraThinMaterial` + 高光描边 + 双层投影 |
| 卡片“大而软”的投影 | `SoftShadow.swift` | `cardShadow()` 三层叠加（1.5 / 12 / 34 半径） |
| 大标题里塞照片、头像叠图 | `HomeView.heroTitle` | `Text` + `Text(Image(...))` 拼接，图片随文字换行 |
| 副标题里的小圆图 | `HomeView.subtitle` | 同上，`chip-mini` |
| 会话行（时间 + 缩略图 + 待投票小图标） | `ChatRow.swift` | `HStack` + `overlay` |
| 图片气泡 + `+2` | `MessageBubble.swift` | 三张 `scaledToFill` + `clipShape`，最后一张 `overlay` 角标 |
| 气泡下的表情回复头像 | `MessageBubble.swift` | `AvatarStack`，`HStack(spacing: -0.34 * size)` |
| 列表底部渐隐 | `ChatListView` | `ScrollView.overlay(alignment: .bottom)` + 三段 `LinearGradient` |
| 底部输入条跟随键盘 | 各屏 `safeAreaInset(edge: .bottom)` | 系统自动把 inset 顶到键盘上方，无需手写通知 |
| 聊天默认滚到底部 | `ThreadView` | `.defaultScrollAnchor(.bottom)`（iOS 17+） |
| “9:41” 状态栏 | — | 真机由系统绘制，改不了；截图时用模拟器状态栏覆盖，见下 |

截图对齐设计稿的小技巧：

```bash
xcrun simctl status_bar booted override --time "9:41" \
  --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcrun simctl status_bar booted clear   # 恢复
```

---

## 四、三个关键实现

### 1. 双版本玻璃

`GlassSurface` 用一个 `ViewModifier` 覆盖两代系统，调用处只写 `.glass(Capsule())`：

```swift
#if compiler(>=6.2)
if #available(iOS 26.0, *) {
    let glass: Glass = interactive ? .regular.interactive() : .regular
    content.glassEffect(glass, in: shape)
} else {
    fallback(content)
}
#else
fallback(content)
#endif
```

为什么需要外层 `#if compiler(>=6.2)`：`glassEffect` 这个符号只存在于 Xcode 26 的 SDK 里，
只写 `if #available` 在旧 Xcode 上会直接编译失败（符号不存在），`#available` 救不了。

低版本的回退路径是 `.ultraThinMaterial` + 顶亮底暗的描边渐变 + 两层阴影，观感大约九成，
但原生 Liquid Glass 的边缘折射/透镜效果无法用纯 SwiftUI 仿出来。

### 2. 大标题内嵌图片

SwiftUI 的 `Text` 支持内嵌图片，并且会跟着文字一起换行——正好是设计稿要的效果：

```swift
Text("Weekend ")
+ Text("Escape to\n").foregroundStyle(Theme.inkTertiary)
+ Text(Image("chip-bali"))          // 120pt 圆角小图
+ Text(" Beautiful Bali\n")
+ Text(Image("chip-travelers"))     // 三个头像叠好的一张透明图
+ Text(" 3 traveler")
```

三个要点：

- **不能给内嵌图片加圆角**。`Text` 里的图片没有 `clipShape` 这类修饰符，所以圆角/圆形是
  出图时做进透明通道的（`Tools/make_assets.py` 里的 `round_mask` / `circle_mask`）。
- **`+` 链里只能放返回 `Text` 的修饰符**。`Text.foregroundStyle(_:)`（iOS 17+）和
  `Text.font(_:)` 都有返回 `Text` 的重载，可以拼接；而 `View.foregroundStyle` 返回
  `some View`，混用就会报 `binary operator '+' cannot be applied`。
- 图片按自身逻辑尺寸渲染（本工程的 chip 是 3x 出图，逻辑尺寸 44–104pt）。若在你的字号下
  偏大偏小，改 `Contents.json` 里的 `"scale"` 或重新出图即可。

文案是动态的（多语言 / 用户输入）时，`Text` 拼接就不够了，那时要换 `AttributedString` +
`NSTextAttachment`（包一个 `UILabel` 进 `UIViewRepresentable`），或者自己写一个流式 `Layout`。

### 3. 输入条与键盘

输入条没有手动监听 `keyboardWillShow`，而是挂在 `safeAreaInset(edge: .bottom)` 上，
系统会把它和键盘一起推上去，收起时也自动回落：

```swift
.safeAreaInset(edge: .bottom, spacing: 0) {
    ComposerBar(text: $draft)
        .padding(.bottom, 6)
}
```

---

## 五、性能注意事项

- **不要在 `ScrollView` / `List` 的每一行里用 `.ultraThinMaterial`**。列表行改用纯色 + 静态阴影，
  只有悬浮控件和输入条用真材质。本工程就是这么分的。
- 阴影要分层、别贪大。单个 `radius: 40` 又贵又假；三层小半径叠加更接近设计稿。
- 大量玻璃叠在一起时，可对整组加 `.drawingGroup()` 合批（会牺牲部分实时模糊效果，慎用）。

---

## 六、已知偏差

1. **字体**：设计稿用的是商用无衬线（接近 General Sans / Inter），工程里用系统 SF Pro。
   要 1:1 的话把字体文件拖进工程、在 Info.plist 注册 `UIAppFonts`，再改 `Theme` 里的 `font` 入口。
2. **图片**：全部是脚本生成的抽象插画占位，换成真实照片直接替换 `.imageset` 里的 png 即可，
   文件名不变就不用改代码。
3. **状态栏**：真机上是系统状态栏，稿子里的 9:41 只是设计稿装饰。
4. **返回手势**：三个屏幕都隐藏了系统导航栏（为了还原稿子的自定义顶栏），
   所以侧滑返回会失效，只能点左上角返回按钮。要保留手势得改用 `.toolbarBackground(.hidden)`
   方案或自定义 `UINavigationController` 手势代理。

---

## 七、排查

工程未编译验证，遇到问题优先看这几处：

| 现象 | 大概位置 |
|---|---|
| `cannot find 'glassEffect' in scope` | Xcode 版本低于 26（Swift 6.2）。`#if compiler(>=6.2)` 应已拦住；若你的 Xcode 是 26 但接口名不同，只改 `GlassSurface.body` 一处即可 |
| `binary operator '+' cannot be applied to operands of type 'Text'` | 链里混进了返回 `some View` 的修饰符（常见于 `View.foregroundStyle`），改用 `Text.foregroundStyle` / `.foregroundColor` |
| 内嵌图片巨大 / 极小 | `Assets.xcassets/chip-*.imageset/Contents.json` 的 `scale`，或字号 |
| 找不到图片 | 资源目录没进 target，检查 Build Phases → Copy Bundle Resources |

## 八、CI 与发布（GitHub Actions）

工作流在 `.github/workflows/build.yml`：

| 触发 | 行为 |
|---|---|
| push 到 `main`、PR | macOS runner 上 `xcodegen generate` + `xcodebuild`，产物作为 Actions artifact 保留 30 天 |
| push tag `v*` | 额外创建 GitHub Release，附 `MoveDemo-unsigned.ipa`、`MoveDemo-simulator.zip`、`checksums.txt` |
| 手动 dispatch | 只构建，不发布 |

发版：

```bash
git tag v1.0.0
git push origin v1.0.0
```

产物有两份，都是**未签名**的（CI 里没有开发者证书）：

- `MoveDemo-unsigned.ipa`：真机包，arm64，iOS 17+。结构就是标准的 `Payload/MoveDemo.app`，
  但要用自己的 Apple ID / 开发者证书重签后才能装（Sideloadly、AltStore、爱思等）。
- `MoveDemo-simulator.zip`：模拟器版 `.app`，arm64 + x86_64 通用，拖进模拟器即可运行。

CI 里没有 `xcodeproj`，工程由 `xcodegen generate` 现场生成；版本号取自 tag
（`v1.0.1` → `CFBundleShortVersionString=1.0.1`），build 号取自 `GITHUB_RUN_NUMBER`。
