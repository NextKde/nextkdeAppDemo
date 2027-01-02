# 组件及应用接入

> 当前材质分配、色族与尺寸以 [Gallery 设计语言](GalleryDesign.zh-CN.md) 当前契约为准；下方历史光学实现说明不是默认界面配方。

[English](Components.md)

## 通用工具栏按钮尺寸

独立工具栏图标按钮使用 `LiquidActionButton { toolbarAction: true; iconOnly: true }`，
连排按钮使用 `LiquidActionButtonGroup`。两者统一读取
`LiquidStyle.toolbarButtonHeight`（28 逻辑像素）和 `LiquidStyle.toolbarIconSize`（16）。
工具栏文字按钮也可以设 `toolbarAction: true`，宽度适应文字，最小为两个按钮格宽。
应用不要覆盖尺寸或复制数值；外围布局高度、自定义工具栏图标也应绑定这两个共享属性。
切换材质或 `AppTheme.compactDesign` 不改变工具栏尺寸。仍保留显式自定义尺寸和上下图文规格。

当前目录按用途命名，没有 small/medium 枚举：工具栏 28、普通内容区操作 28、液态弹窗底部 30。
液态操作按钮在非紧凑模式下也默认使用此共享高度；非紧凑实色按钮仍默认 36，上下图文按钮与弹窗底部按钮保留各自规格。

设置表单统一使用 **SettingsGroup** 和 **SettingsItem**，字体层级、普通底板、
紧凑行及可选说明遵循[设置分组与条目规范](Settings.zh-CN.md)。
Gallery“设置分组与条目”和 `demo/settings-demo.qml` 使用同一个主题示例。

## 应用接入的焦点规则

遵循 [Gallery 设计语言](GalleryDesign.zh-CN.md) 的“焦点与选中规则”。液态输入／搜索、
按钮和选择器获得焦点或被选中时保留玻璃边缘，不得在控件或应用包装层额外添加蓝色／
强调色边框、外部焦点环。仅普通实色形态使用 `AppTheme.focusRing` 语义样式，禁止硬编码颜色。
保留键盘焦点、编辑、激活及无障碍行为。本条优先于下方历史实现记录中的通用焦点环说法；
历史记录不能作为全部旧控件已经符合新规则的证据。

## 通用提示气泡

悬停与键盘帮助统一使用液态 `KosToolTip`，不使用 Qt 默认附加 ToolTip 样式。
[提示气泡规范与 API](Tooltips.zh-CN.md) 统一 0.7 背景覆盖强度、14px 圆角、
水平 10px／垂直 5px 内边距、11px 普通字重不透明文字、真实同窗采样及截断提示策略。

## 应用中的悬浮面板

遵循 [Gallery 设计语言](GalleryDesign.zh-CN.md) 的“悬浮面板材质规则”。右键菜单、搜索下拉、
选择器选项弹层和 Popover 的面板背景统一使用一层液态材质；内部栏目、候选行、菜单项，
以及悬停／选中／按下填充均为普通材质，使用 Button 实现也不例外。文字前景保持不透明，
使用真实同窗采样与 QML 模糊，并提供不透明回退。不得给每行套液态材质或额外蓝色焦点边框；
下方文字干扰可读性时提高背景覆盖强度。

## 液态玻璃数字

`LiquidGlassNumber` 是只读的大号玻璃字组件，适合温度、时钟和重点数值。
宿主通过 `text` 提供格式化后的内容，支持字体中的数字、正负号、小数点、冒号和度数符号。
小字号标签和长段文字保持普通文字。

使用同级 `LiquidBackdrop` 采样数字后面的真实窗口内场景。组件按真实字形裁切背景，
对笔画内部做模糊和圆润倒角折射。QML `MultiEffect` 负责柔化字形场，
`ShaderEffect` 据此计算同坐标系的柔和投影、背景透射、折射和方向性高光；仅靠 shadow 不会产生背景模糊或折射。
不使用 KWin 液态插件、原生模糊请求或桌面采集。

```qml
LiquidBackdrop { id: numberBackdrop; sourceItem: scene; registerAsDefault: false }
LiquidGlassNumber {
    anchors.centerIn: parent
    text: "−3.5°"
    font.pixelSize: 144
    backdrop: numberBackdrop
    thickness: 5
    refractionStrength: 8
    blurRadius: 1.5
}
```

`scene`、采样器与数字必须是独立同级子树，采样源不得包含数字自身。支持普通二维变换
和滚动时的坐标映射，不支持透视变换。`thickness`、`refractionStrength`、`blurRadius`
分别控制厚度、位移和模糊，单位为逻辑像素。`tintStrength` 默认 .08，
`reflectionStrength` 默认 .75，`shadowOpacity` 默认 .16；`font` 控制字体、字号和字重，默认 Black 粗字重为玻璃内部留出充分空间。
隐式尺寸包含倒角和投影留白，布局时应保留该空间。

`reduceTransparency` 默认跟随 AppTheme。减少透明效果、背景缺失或不符合采样约定、
软件渲染时，使用 `fallbackColor`（默认 AppTheme.text）显示清晰普通数字。
无障碍名称只暴露一次 `text`，内部字形掩码不参与朗读。组件自身没有动画；宿主负责背景
动态并遵循 AppTheme.reduceMotion。Gallery 的“液态玻璃数字”页包含可编辑内容、
预设数值、光学参数及减少透明效果对照。

## 目录及状态

| 用途 | 组件 | 状态约定 |
| --- | --- | --- |
| 共享窗口内采样 | `LiquidBackdrop` | 宿主提供独立的场景子树 |
| 玻璃数字 | `LiquidGlassNumber` | 宿主格式化文字，提供同级背景采样源 |
| 材质及容器 | `LiquidSurface`、`LiquidCard` | 宿主提供几何、背景源及可读性策略 |
| 操作及导航 | `LiquidActionButton`、`LiquidNavigationButton` | 处理 `clicked()`，宿主持有当前页面 |
| 组合图标按钮 | `LiquidActionButtonGroup` | 提供图标、名称及可选的 `enabledActions` 布尔数组，由宿主处理 `triggered(index)`；液态组键盘聚焦时保留玻璃边缘 |
| 输入 | `LiquidTextField` | Qt Quick Controls 的文字编辑及确认 |
| 独立选项 | `LiquidCheckBox` | 原生 `checked` / `toggled()` 行为 |
| 设置开关 | `LiquidGlassSwitch` | 接收 `toggled(bool)` 并更新宿主状态 |
| 数值 | `LiquidSlider` | 归一化 0–1、预览、提交及取消 |
| 选择 | `LiquidSelect` | 宿主确认 `activated(int)` |
| 分页 | `LiquidSegmentedControl` | 宿主确认 `selectionRequested(int)` |
| 导航透镜 | `LiquidNavBar` | 宿主确认 `selectionChanged(int)` |
| 模态反馈 | `LiquidDialog` | `open()`、`close()`、`accepted()` 和 `rejected()` |
| 应用基础 | `AppTheme`、`KosApplicationWindow`、`KosEmptyState`、`KosKineticScroll` | 应用负责偏好、内容和业务操作 |

Gallery 加载 `demo/gallery/examples` 下的真实文件，代码面板读取同一文件，
只把 Demo 的目录导入替换为 `import Kos.Ui` 别名以便复制到应用。
切换页面会重建示例，不持久化操作。目录及双语 API 说明归属
`demo/gallery/ComponentCatalog.mjs`。

`LiquidTextField` 使用 `materialForm: false`、`liquidFinish: true` 启用液态表面。
紧凑默认高度为 28px，与 `LiquidActionButton` 一致。同一位置的输入框与按钮等高：
内容区行内暂用 20px、普通非液态 Dialog 24px、工具栏 26px、液态 Dialog 30px。
小实色输入框用 6px 圆角；液态输入框及 28px 起的实色输入框用药丸形。
支持两种形态的控件使用 `materialForm: false` 保留液态外观。
`LiquidSelect.appearanceMode` 接收 `system`、`light`、`dark`。
AppTheme 提供语义颜色和减少动效策略；应用可覆盖已开放的输入属性。

## 提供背景

```qml
import QtQuick
import QtQuick.Window
import Kos.Ui

Window {
    width: 720
    height: 480
    visible: true

    Item {
        anchors.fill: parent
        Rectangle {
            id: scene
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: "#246b82" }
                GradientStop { position: 1; color: "#a96e94" }
            }
        }
        LiquidBackdrop { id: sceneBackdrop; sourceItem: scene }
        LiquidSurface {
            anchors.centerIn: parent
            width: 320
            height: 180
            radius: 12
            backdrop: sceneBackdrop
            adaptiveGlass: true
            refractionStrength: .6
            magnification: 1
            reflectionStrength: .12
            Button {
                anchors.centerIn: parent
                text: "Continue"
            }
        }
    }
}
```

背景源与使用它的表面必须是同一窗口中彼此独立的子树，不能采样包含玻璃自身的
卡片或窗口内容根节点。`hideSource` 默认 false，一个可见场景即可供多个表面使用，
无需复制。`active: false` 释放捕获资源；`resolutionScale` 控制采样密度，
`maximumTextureSize` 默认将最长边限制为 2048 像素。

`registerAsDefault: true` 时，当前窗口的表面通过 `LiquidStyle.backdropFor(window)`
查找采样器。局部场景使用 `registerAsDefault: false` 及显式 `backdrop`，
默认源不能跨窗口串用。

`refractionStrength` 和 `edgeWidth` 使用逻辑像素。`magnification: 1` 关闭中心放大，
同时设置 `refractionStrength: 0` 可关闭边缘位移；`blurStrength: 0` 关闭模糊扩散。
`readability` 控制可读性处理。滑块使用该核心采样自身同级轨道，并裁去透镜下方的
原始可见轨道，避免未折射的进度边缘重叠。

Alpha 透明是独立操作。透出桌面时，窗口及父容器背景必须透明，还要移除对应区域
下方的不透明图片及采样副本。仅对材质背景设置不透明度；需要让重叠材质一起淡出时
进行分组，文字和交互内容保持不透明。Gallery 左侧导航按 GalleryDesign.zh-CN.md 的 `.95` 整块普通面板规则，
用 QML 模糊其下方真实应用内容；窗口底色保持不透明，不透出或模糊桌面。

## 贴边侧栏背景

遵循[应用贴边侧栏规范](GalleryDesign.zh-CN.md#应用贴边侧栏)。
可以沿用宿主现有导航布局，或将背景作为 `KosSidebar` 的第一个子项，
沿用其默认展开宽度。示例中的 `shelfUnderSidebar` 与 `sharedBackdrop`
由宿主提供。如果始终没有内容滑入侧栏下方，可以省略 `backdrop` 绑定。

```qml
KosSidebar {
    floating: false
    surfaceColor: "transparent"
    LiquidSidebarSurface {
        id: sidebar
        anchors.fill: parent
        backdrop: shelfUnderSidebar ? sharedBackdrop : null
    }
    // 在背景之后放置导航行。
}
```

**侧栏环境色。** 在共享组件上设置 `ambientColor: true`，只柔化真正滑入侧栏下方的同窗内容。
窗口以实色清屏。此模式忽略 `nativeBlur` 和 `allowUnblurredTint`，因为合成器可能
先停用模糊，应用稍后才能替换已提交的半透明画面，导致下层的文字与图标短暂露出。
原有模式仍可按需接入平台适配器。

中性底色在浅色下至少占 90%，深色下至少占 92%。仅在同窗采样有效时，
将光学采样缩成小纹理（236 × 680 的侧栏请求 16 × 46 个纹素），
在低分辨率下柔化后平滑放大。无来源时保持中性实色。不要拉伸相邻内容、
复制壁纸或定时采样。

**可选的壁纸色板。** 在环境色模式下，宿主可通过 `wallpaperColors` 传入已确认壁纸的两种不透明颜色。
真实滑入的封面优先。仅在需要时创建 8 × 16 的小色场，用两团大范围柔和颜色共用原来的
10% 或 8% 配额。没有有效色板、减少透明或软件渲染时保持中性实色。
色场不读取图片、不使用动画或逐帧计时器。不可用主题强调色冒充壁纸颜色。

Linux 宿主可选择在定义 QML 目标后包含 `shared/platform/sidebar/KosWallpaperPalette.cmake`，
调用 `kos_add_wallpaper_palette(my_app)` 并绑定 `wallpaperColors: KosWallpaperPalette.colors`。
桌面需单独提供同名会话总线服务与接口 `org.nextkde.WallpaperPalette1`，对象路径
`/org/nextkde/WallpaperPalette1`。只读方法 `Read() → ay` 返回两个 sRGB 三元组共六字节或空数组。
缓存变化后通过 `Changed(ay)` 直接发送同一份颜色数据。客户端不会拉起服务，服务离线后丢弃旧色板。
此功能在 Flatpak 中只需要 `--talk-name=org.nextkde.WallpaperPalette1`。没有服务或授权时按无色板处理。
不应添加桌面配置、壁纸文件或整个总线的访问权限。仅支持该接口的桌面才会提供壁纸色。
旧桌面上没有应用内内容覆盖时，侧栏保持中性底色。

**同窗光学效果。** 侧栏和工具栏覆盖同一场景时，共用一个同级 `LiquidBackdrop`。
建议以 `resolutionScale: .5`、`maximumTextureSize: 1024`（纹理最长边）、
`blur: available ? .45 : 0` 为起点。这些设置仅用于光学纹理，
正文与工具栏仍按原分辨率绘制。按真实坐标映射同窗内容，
排除侧栏、导航、工具栏浮层及采样器自身。隐藏、最小化、开启减少透明或
最后一个使用者不再需要纹理时停用采样。让 Qt 按场景变化刷新，
不使用定时器或逐帧循环驱动更新。

**可选原生模糊。** 宿主调用 `qt_add_qml_module` 创建应用 QML 目标后，
引入 `shared/platform/sidebar/KosSidebarBlur.cmake` 并调用
`kos_add_sidebar_blur(my_app)`。该函数在宿主目标中注册不绘制内容的
`KosSidebarBlur` 类型。可移植的 `Kos.Ui` 模块不依赖 KWin。

1. 创建第一个窗口前调用 `QQuickWindow::setDefaultAlphaBuffer(true)`。
2. 在 `LiquidSidebarSurface` 中添加 `nativeBlur: KosSidebarBlur {}`，
   窗口清屏色始终保持透明。使用 `visible: !sidebar.nativeTransparencyActive` 的实色背景项负责回退。
   如果把窗口清屏色切换成实色，缩放或全屏切换后可能会残留 Wayland 不透明区域。
   侧栏正下方留空，正文其他像素均由应用不透明绘制。
   若宿主接受无模糊时透出少量清晰的背景细节，可设置 `allowUnblurredTint: true`。
   适配器必须确认窗口能进行透明合成。
3. 每个窗口只设一个矩形模糊区域的管理者。适配器按逻辑坐标与窗口和裁切祖先求交，
   几何或缩放变化后重新提交请求。通过 KF6 WindowSystem 指定区域，
   模糊半径由 KWin 决定。不得修改系统设置、安装额外特效或把桌面复制到 QML 纹理。

| 条件 | 预期结果 |
| --- | --- |
| 原生模糊生效，`backdrop: null` | `sampling` 为 false。只有中性侧栏底色透出环境色，浅色 90%、深色 92% 不透明。 |
| 侧栏下方有有效内容 | 使用同窗纹理做弱边缘折射，放大倍率为 1。底色保持稳定，文字完全不透明。 |
| 无原生模糊 | 默认实色。宿主显式启用后，在支持透明合成的窗口上保留相同底色，不请求模糊。 |
| 同窗采样源失效或暂停 | 停止同窗折射，保留当前底色。 |
| 减少透明或 Qt Quick 软件后端 | 纯色背景，停止侧栏采样。 |

在 Linux 上，适配器同时检查当前 Wayland 连接公布的协议和 KF6 WindowSystem 的实际能力。
沙箱无需访问会话总线上的 `org.kde.KWin`。需要兼容 X11 合成的应用可显式使用
`kos_add_sidebar_blur(my_app X11)`。无有效透明合成能力时保持实色。
模糊协议消失，窗口隐藏、最小化、全屏，或模糊区域完全被裁切时，
适配器撤销原生模糊。`nativeBlurActive` 表示已请求模糊，合成器的实际输出须查看合成画面。

### 侧栏验收

在临时图形虚拟机或托管 CI 中，从仓库根目录运行 Qt 6 的
`qmltestrunner -input tests/tst_sidebarsurface.qml`，再设置
`QT_QUICK_BACKEND=software` 重跑。该测试以标记项代替原生适配器。
验证原生路径须在接入了透明窗口的实际应用中进行。

1. 使用合成彩色壁纸，保持侧栏下方无应用内容。在相同位置和尺寸下比较浅深色。
   检查客户端纯底色区域的 alpha，浅色和深色分别约为 230/255、235/255，
   允许一级取整误差。正文应为 255/255。通过 KWin 的整屏或区域合成截图观察
   淡淡的环境色，不能从已合成的 PNG 推断客户端 alpha。
2. 另起关闭模糊的隔离会话，默认两区都应为 255/255。显式启用无模糊透色的合成窗口
   侧栏应保持 230/255 或 235/255，正文仍为 255/255。再验证减少透明开关及恢复，
   调整窗口大小、缩放比例、最小化并恢复，检查区域是否正确。
   将真实内容滚入、滚出侧栏下方，确认工具栏与文字保持清晰。
3. 在目标 GPU 上以相同缩放比例、内容和滚动路径比较开启效果与实色状态。
   记录渲染器、静止时提交帧数、CPU/GPU 占用和滚动帧耗时。
   软件渲染结果单列。仅凭静止帧数无法判断硬件 GPU 开销。

## 链接静态模块

在已有 Qt Quick 应用的 CMake 工程里，找到所需 Qt 组件并创建应用目标后：

```cmake
add_subdirectory(/path/to/nextkdeAppDemo/shared/qml kos-ui)
target_link_libraries(my_app PRIVATE Kos::Ui Kos::UiPlugin)
```

父工程需要提供 Qt 6.8+ 的 Core、Gui、Qml、Quick、QuickControls2 和 QuickDialogs2。
运行环境还需提供已导入的 QML 模块，包括原有开关及导航效果使用的
Qt5Compat.GraphicalEffects。应用中使用 `import Kos.Ui`，本仓库不附带 NextKde 应用运行时。

源码预览使用 `demo/Kos/Ui/{foundation,controls,i18n}`，保留这些仓库内软链接。
新增类型时维护 qmldir 导出，不要把另一份组件实现复制进各应用。

### 应用的版本化依赖

使用 [GitHub Releases](https://github.com/NextKde/nextkdeAppDemo/releases) 中的源码版本，
而不是没有固定提交的同级工作区。应用首次接入时：

```sh
git submodule add https://github.com/NextKde/nextkdeAppDemo.git third_party/nextkdeAppDemo
git -C third_party/nextkdeAppDemo checkout --detach v0.1.0-rc.1
git add .gitmodules third_party/nextkdeAppDemo
```

只在该标签实际发布后执行。父仓库提交记录的是精确的上游提交，而非移动分支。
上述 CMake 接入路径改为 `third_party/nextkdeAppDemo/shared/qml`。
新贡献者使用 `git clone --recurse-submodules`；已有 checkout 执行
`git submodule update --init --recursive`。GitHub 自动生成的应用源码 ZIP/tarball 不包含子模块。

升级时在子模块获取标签，检出选定新版本，运行应用回归后提交 gitlink 更新。
不移动已发布标签，也不自动追随最新 Release。通用修改在 canonical 仓库完成并发布新版本，
不要形成应用专属组件分叉。应用可提供显式本地源码路径覆盖用于联调；默认及发布构建
应使用固定依赖。若 CMake 缓存了覆盖路径，返回固定依赖时使用新的构建目录。

这些版本提供源码和已提交 shader 资源，不是二进制 SDK 或可安装的 `find_package` 包。
应用仍需提供 Qt 及运行时 QML 模块。QML 导入版本与源码发布版本相互独立。

## 着色器及审阅

可移植着色器源码和两个 QSB 位于 `shared/qml/controls/shaders`。
需要重新生成时，在虚拟机或托管 CI 中执行：

```sh
bash shared/qml/controls/shaders/compile.sh
```

GLSL 及匹配的两个 QSB 一起提交。脚本使用 Qt 6 变体及 QSB 格式 64。
本次从主项目工作区成对复制源码和已提交资源，没有重新烘焙或运行它们。

这些着色器无法直接取得真实桌面纹理。普通透明窗口通过合成器常规合成显示，
不能从成功迁出源码推断 KWin 模糊、桌面采集、GPU 验收或性能测量已完成。

`KosWindowControls` 默认仍为全屏/最小化/关闭。桌面应用可设 `maximizeMode: true`
使用最大化/还原，并通过 `circleSize`、`buttonWidth`、`buttonHeight` 与 `spacing`
适配窗口骨架；默认18px圆点、22×32按钮和10px间距保持不变。

`LiquidActionButton.iconOnly` 默认 false。设为 true 后，使用36px紧凑宽度，
取消文字按钮的左右内边距，图标居中且不省略。纯符号应提供 `Accessible.name`。
禁用态保留原透明度处理；Gallery 同时展示启用与禁用示例。

> 以下光学修订说明用于解释 API 演进；当前材质及外观遵循上方链接的契约。
> 历史运行描述仅限当时修改，不代表当前验证状态。

### 方向性反光与输入文字

LiquidSurface 使用圆角形状法线产生方向性的正光，移除了全周双描边与固定上下浮雕渐变。
reflectionStrength/rimColor 属性保留，控制柔光弧与弱面内反射；独立无纹理shader保证有无
backdrop时反光一致。软件路径为克制的方向性Canvas光弧，不声称采样光学。
按钮新增可选显式backdrop，普通态收敛、悬停/按下轻增并尊重减少动态。
输入框文字、占位和选区颜色按材质区分，显式覆盖仍有效；液态输入不显示焦点环。
Gallery按钮页包含真实彩色条纹纹理及启用/禁用按钮、中英文输入，可实际悬停/按下/Tab/选择。
编译和shader bake不等于视觉验收。

各控件光学与审阅边界见下文。保留 Material 分支与键盘行为，描边外观遵循上方
当前焦点规则。复用共享表面本身不代表交互或视觉验收。

### 选择器闭合场与弹层

`LiquidSelect.plainTrigger: true` 使用纯当前值触发区，不画按钮底板、描边、
投影或悬停底色。设置场景搭配 `indicatorStyle: "upDown"`。该属性不改变菜单
材质或宿主确认状态的契约；`popupOpened` 表示打开过渡已完成。

LiquidSelect 的闭合按钮直接复用 LiquidActionButton：materialForm 为 true 时是普通
实色下拉框，为 false 时与液态 Button 共用填充、高光、折射和悬停外观。
liquidIntensity 共用 Button 的强度档位；shadowEnabled 默认关闭，shadowLevel 共用
阴影档位。箭头使用矢量图标。appearanceMode 继续支持独立的深浅色外观。
Button 新增的 darkAppearance、reduceMotion 默认跟随 AppTheme，原调用方默认效果不变。

浅色主题下，Select 的实色触发按钮和默认选项弹层使用 `#f6f6f6`，液态触发按钮保留采样表面。
选项弹层保留实色/液态分支及 sheetColor，backdrop 提供有效窗口内纹理。
activated(index)、乐观选择及宿主确认/回滚契约不变。液态 Select 不显示焦点描边，
实色 Select 保留贴边的语义焦点环；液态选项悬停使用中性色，实色选项保留蓝色填充。Tab、方向键、
Enter、Escape 操作，过渡尊重减少动态。Gallery 展示液态、禁用和普通款。
按钮页的旋转条纹源现裁切在场景边界内，不改变玻璃自身裁切与采样映射。

### 开关与分段控件反光审阅

非Material的LiquidGlassSwitch轨道、拇指与展开透镜改用LiquidSurface方向性反光，
展开透镜采样真实同级轨道；移除全周白/红/青描边及固定浮雕。保留位移、展开、
回弹动画时长，减少动态时关闭动画。Space/Enter与无障碍激活只发toggled请求，
不覆盖宿主checked绑定；真实焦点环独立保留。
LiquidSegmentedControl保留几何、selectionRequested乐观选择、宿主确认与超时回滚。
液态透镜共享Surface，支持有效backdrop，移除旧白圈、垂直浮雕和透镜阴影；
Material填充/轮廓保留。Gallery含禁用/Material对照及真实条纹采样场景。
审阅钩子调用真实按下/释放状态路径；状态驱动连续帧不能代替指针/键盘事件验收。
仍须审阅浅深色展开和移动过程；导航表面的接入见下文。

### 导航透镜

LiquidNavBar非Material轨道、静止拇指、活动透镜共享方向性LiquidSurface，移除
RGB/白色闭合描边、固定高光斑及垂直深度渐变。可选backdrop提供真实窗口内纹理，
透镜保留部分透明度，使原有透镜下方的图标/文字可读。Material填充与选中文字角色
独立保留，不引入桌面纹理或合成器访问。
保留原有可变currentIndex/selectionChanged契约、桌面点击指针行为、16ms弹簧积分、
100ms显示层缓动和280ms活动超时；减少动态直接定位。增加独立焦点指示及
Tab/方向键/Home/End/Space/Enter路径，禁用时拒绝激活。真实事件/辅助技术验收仍待
独立审阅。Gallery含裁切真实彩条、禁用/Material对照。可选状态序列记录实际elapsed，
保留全部GPU抓帧后才压缩PNG，避免编码阻塞动画；状态入口实图不等同键鼠事件验收。

### 共享矢量图标

VectorIcon新增一致的原创描线音乐/播放控制图形。LiquidActionButton.iconName默认
空字符串，非空时居中绘制矢量图标，iconSize默认16，原text/iconOnly用法保留。
LiquidNavigationButton的iconName/iconColor提供可选16px图标，cornerRadius默认保持10。
`specificationFontSize` 可覆盖普通导航行的默认字号；Gallery 侧栏设为 12px。
`specificationSelectedVerticalInset` 只收紧选中行的实色填充；Gallery 上下各用 2px。
`specificationSelectedFillColor` 和 `specificationHoverFillColor` 允许宿主分别设置两种普通实色填充；Gallery 的选中项为蓝色，浅色主题悬停为 `#dbdbdd`。
`specificationSelectedTextColor` 设置选中行文字色；Gallery 使用白色。
纯图标操作需无障碍名称，导航与播放不再依赖字体符号。

ActionButton光学：内容保留按压压缩，背景透镜轻微展开；实际hover/down驱动
折射/放大/反光并遵循reduceMotion。只读sampling/opticalExpansion/opticalRefraction/
opticalMagnification/opticalReflection可查询实际动画值；动作及backdrop仍由宿主提供。

新增兼容的应用配色覆盖：ActionButton的textColor/iconColor/surfaceColor/accentColor/
focusRingColor/keyboardFocusOnly；NavigationButton的selectionColor/hoverColor/
focusRingColor/keyboardFocusOnly；Select的focusRingColor/selectedTextColor独立于accentColor。
默认配色与焦点行为保持原样。LiquidCard新增材质光学参数、可选shadowEnabled（默认false）
及只读sampling；浮动消费方须提供排除自身且包含真实滚动内容的同窗sibling backdrop。

LiquidBackdrop.blur (default 0) optionally prefilters the actual sibling scene with a continuous QML blur for larger panels; consumers retain local refraction and lighting.

LiquidSurface.diffuseStrength默认0，仅影响未采样底层：连续低对比面光与静态细颗粒保持tintStrength透明度，不模糊外部像素；软件渲染保留纯色退化路径。

LiquidSurface.convexLens默认false：四阶凸面边缘法线同时控制Snell折射和薄方向高光，
中心保持坐标连续，refractionStrength为0时不位移。共享按钮和液态输入启用此profile，
保留focus/Material/disabled契约；Card/播放器保持原profile。LiquidBackdrop.rawTexture
配合LiquidSurface.unfilteredBackdrop可将同一真实隐藏场景供给右侧清晰裁剪显示和另一个
连续模糊的镜片，所有消费者必须排除在源之外。半透明折射层下不得再画原始清晰内容，
以免漏出未折射副本形成双影。


## 液态强度档位（2026-10-22）

按钮 LiquidActionButton、输入 LiquidTextField 新增 liquidIntensity：light（轻）、medium（中）、strong（强）。默认跟随 LiquidStyle.intensityLevel=medium，保持现有中档参数；Gallery框架使用普通控件，导航搜索显式使用轻档液态；液态示例可显式选择强度。档位联动折射、放大、高光、局部模糊和向内染色；布局、字体、填充透明度不变。现有shader将向内染色上限限制为.10，所以中强两档此项相同，强档提高其他光学值。其他组件类型尚未接入档位。未截图、未运行验证。


2026-10-22 填充修订：液态按钮和输入禁用原自适应向内染色，改为上下各3px白色10%→0渐隐。普通液态填充中心#f2f2f4向外椭圆渐变至#c4c4c8，两种主题使用同一灰白/灰色配色，默认20%与hover25%保持不变。主题色主操作按钮保留accent。折射shader关闭原均匀填充，由共享LiquidSurface单次绘制渐变，不重复叠加平色；对角高光与档位光学值不变。新增QML绘制无需更改或重烘焙QSB。未运行验证。


## Gallery 紧凑组合

以 [Gallery 设计语言](GalleryDesign.zh-CN.md) 当前契约为准。Gallery 启用
`AppTheme.compactDesign`：正文 13、按钮高 28、搜索高 30、导航行高 30、列表行高 32、
工具栏高 48。普通区域使用内容／控件语义色，Dialog 与按钮使用不同亮度的背景。

紧凑模式不决定材质。`LiquidActionButton`、`LiquidSelect` 保留液态默认形态。
实色操作按钮低于 28px 时用 6px 圆角，28px 及以上用药丸形；液态操作按钮保持药丸形。
液态和实色 Select 的闭合触发框都保持药丸形；展开弹框使用 8px 圆角与 24px 选项行高，每行悬停背景只覆盖本行。`fieldRadius` 仍为只读值。
`LiquidCard.materialForm` 默认 false，普通容器显式设为 true；
`LiquidTextField.specificationForm` 仍需显式启用。Gallery 保留液态示例与实色对照，
按钮、输入框和下拉选择两种材质的默认高度均为 28；Gallery 侧栏搜索按自身布局显式使用 30px。

`LiquidSurface.adaptiveGlass` 与 `LiquidActionButton.adaptiveGlass` 复用已有采样 shader
及按像素亮度处理，不使用固定 RGB 填充冒充玻璃。缺少采样、软件渲染或减少透明度
时降级为普通材质。界面组合规则不用于删减组件目录中的液态形态。Gallery 原位整宽矩形浮动区域以 95% 材质覆盖本应用内容，不另建内缩圆角块，装饰器保持原位；顶部按钮与选择器使用轻档液态，左侧背景采用整块普通面板、`.95` 背景不透明度与 QML 模糊，不做悬浮卡片或容器级液态效果，目录分组与导航条目不使用液态，选中／悬停／按下使用普通填充；导航栏上的搜索框和操作按钮显式使用轻档液态并采样独立侧栏材质。
`LiquidCard.adaptiveGlass` 传给共享表面；其内部控件保持普通材质，不启用嵌套采样。

Select 的键盘焦点由外层持有；仅实色形态绘制贴边焦点环。
这些改动不改变宿主状态、公开信号与弹层选择回写契约。应明确要求在本机打开的
预览已加载并热重载成功；完整交互与视觉验收尚未完成。

紧凑按钮文字为 11px、Font.Medium（500）；输入框文字仍为 11px、Font.Normal（400），均垂直居中，
常规高度上下内边距 4px，低于 26px 的输入框改用 2px；常规左右内边距 12px。
浅色主题液态输入正文用稍浅的深灰，实色输入用纯黑；深色主题液态输入使用较柔和的浅色，实色输入沿用 AppTheme 文字色。液态输入不显示焦点描边，文字选区使用中性灰；实色输入保留强调色。紧凑下拉框文字使用 11px、Font.Medium（500），闭合框与选项一致。
字号统一来自 AppTheme.compactControlFontSize，液态与实色形态共用规格。

Gallery 要求仅对浮动区域及左侧导航的背景材质层设置 95% 不透明度；QML MultiEffect 采样本应用真实滚动内容，
浮动区域不绘制底部阴影。窗口与内容底色保持不透明，不透出外部窗口。
示例背景不作为主区采样源；顶部控件采样材质，装饰器保持原位。
左侧导航采样自身覆盖区域下的真实内容，排除导航材质及控件；`LiquidBackdrop.blur`
采用 QML shader／MultiEffect blur，不用 DropShadow 代替背景模糊，也不调用 KWin 液态插件。
缺少有效源或减少透明度时使用实心回退。2026-10-27 规则更新及实现状态见 GalleryDesign.zh-CN.md。

Gallery 未滚动时顶部与正文为同底色完整平面，无独立阴影或高光；
真实页面内容滚入顶部下方后（scrollOffset > 12px）才开启 95% 材质与模糊，不添加阴影。
回顶恢复平面，控件与装饰器位置不变，顶部液态按钮自身材质保持不变。

### 分段选择的几何与动效

工具栏内的 `LiquidSegmentedControl.height` 设为 26px，与工具栏按钮一致。
选中胶囊四周统一内缩 2px，圆角为高度的一半；首尾选中项与外轨道端部同心。
液态选中态持续使用 `selectionColor` 着色，轨道使用 `backgroundColor`。
默认使用中性色，不添加强调色焦点框或选中外框；紧凑文字使用共享的 11px 控件字号。

选择变化时，透镜平移并短暂拉伸、压缩、回弹归位，键盘切换同样生效；
按压反馈单独处理。减少动态效果会关闭位移和形变，实色模式保持普通静态选中态。
保留宿主确认选择和未确认回退的行为。上述尺寸与时长是本组件的实现取值，
不是测量得到的 macOS 27 参数。Apple 的 macOS 27 发布说明区分了内容导航的
`tabs` 和属性值选择分段控件，但不能据此声称本组件与系统像素或动画完全一致。

分段控件提供 `fontWeight`（默认 Normal）和 `selectedFontWeight`（默认 DemiBold）；宿主需要统一略加粗时，可将两者均设为 Medium。

## 浮动 Dialog

统一使用 `LiquidDialog`，32px G2 大圆角、背景不透明度 0.95、真实同窗口 QML 模糊折射，内部实体按钮和表单。参见 [完整规格](Dialogs.zh-CN.md)。

通用浮层材质：`LiquidPanelSurface` + `LiquidBackdrop`，默认覆盖率由
`LiquidStyle.panelMaterialOpacity` 统一为 0.95。Dialog 使用同一实现；先模糊折射，
再混入底色，只合成一次，不能再透出未经模糊的原图。完整配方见 GalleryDesign.zh-CN.md。

## 带箭头的操作弹层

工具栏操作入口统一使用 `LiquidPopover`、`LiquidPopoverItem`、`LiquidPopoverSurface`，详见[规格](Popovers.zh-CN.md)。

窗口按钮遵循[布局与绘制权规范](WindowControls.zh-CN.md)：实际按钮列表、应用自绘回退、可选宿主适配器。
