# DeskPet

[简体中文](#简体中文) · [English](#english)

## 简体中文

DeskPet 是一款离线运行的 macOS 桌面猫咪。小猫会在桌面上散步、抬爪、打盹。专注倒计时结束时，一只大猫会走进屏幕，翻肚休息。

### 快速开始

1. 双击 `build/DeskPet.app`。如果还没有应用，先按[构建与测试](#构建与测试)生成。
2. 点击菜单栏的**爪印**，可显示或隐藏小猫、切换睡觉模式，或设置 1–180 分钟的专注倒计时。
3. 点击「开始」计时。可以随时暂停、继续或重置。退出应用会取消倒计时。
4. 想直接看大猫，点击「预览巨大猫」。按 **Esc** 或点击右上角「关闭 ×」结束展示。

### 和小猫互动

| 操作 | 小猫的反应 |
| --- | --- |
| 鼠标靠近待机的小猫 | 完整播放一次抬爪动画。鼠标停留时不会重复，移开再靠近可重新触发。 |
| 点击头顶、脸颊或胸口 | 小猫眯眼低头，冒出爱心。点击其他部位会播放一次抬爪动画。 |
| 长按 0.32 秒或拖动超过 4 点 | 抱起小猫。松手后它通常会跳下 118 点，约 0.45 秒后触地，屈腿站稳。应用会记住落点。 |
| 右键点击小猫 | 可选择坐好、向左走、向右走、抬爪、摸摸或小睡。 |

鼠标远离时，小猫待机 9–23 秒后会随机选择动作。打开菜单栏的「睡觉」可让它持续睡眠。右键选择动作可唤醒它。

### 动画与素材

小猫的动作直接逐帧播放，切换时立即开始新动作，不做渐变或插帧。修改素材后请重新构建并重启应用。

| 素材 | 用途 |
| --- | --- |
| [Assets/small/](Assets/small/) | `idle.gif` 用于待机和眯眼，`click.gif` 用于抬爪，`walk.gif` 用于左右行走，`sleep.gif` 用于睡觉。 |
| [lift.png](Assets/lift.png) 和 [jump.png](Assets/jump.png) | 抱起、悬空和落地的逐帧素材。[Tools/Poses.swift](Tools/Poses.swift) 切分画面并导出 `Assets/carry.gif`。 |
| [2nd.mp4](Assets/giant/2nd.mp4) | 全屏大猫的绿幕原片，848 × 480，24 帧/秒。 |

构建时，[Tools/prepare.py](Tools/prepare.py) 会去除小猫 GIF 的绿色背景，保留原文件。替换素材时请使用绿幕或透明背景，避免主体含有绿色。

大猫在小猫所在的屏幕上静音播放。应用实时去绿，透明区域允许鼠标穿透。大猫走入后，画面随卧下动作放大，从约第 7.5 秒起的翻肚甩尾片段会往返循环。更换视频时，可在 [Sources/Giant.swift](Sources/Giant.swift) 调整循环起点和去绿参数。

### 构建与测试

在 macOS 上准备好 Swift 编译器、Python 3 和 Pillow，然后在项目根目录运行以下命令。构建脚本会为本机生成的应用做临时签名。

```sh
./build.sh
open build/DeskPet.app
```

运行倒计时测试，检查暂停、继续、重置、跨过截止时间和防止重复触发。

```sh
swiftc -module-cache-path build/cache Sources/Countdown.swift Tests/main.swift -o build/tests && build/tests
```

运行冒烟测试。测试会短暂显示小猫和小窗大猫，检查互动、透明区域和播放流程，导出 `build/motion-preview.gif` 与 `build/carry-preview.gif` 后退出。

```sh
build/DeskPet.app/Contents/MacOS/DeskPet --smoke-test
```

手动验收时，建议检查快速点击透明区域、跨屏拖动、断开副屏、Mac 睡眠期间倒计时到期，以及长时间播放时的资源占用。

## English

DeskPet is an offline desktop cat for macOS. The cat wanders across your desktop, raises a paw, and naps. When your focus timer ends, a giant cat walks onto the screen and rolls over for a rest.

### Quick start

1. Double-click `build/DeskPet.app`. If the app is missing, follow [Build and test](#build-and-test) first.
2. Click the **paw icon** in the menu bar to show or hide the cat (显示桌宠), toggle sleep mode (睡觉), or set a focus timer for 1–180 minutes.
3. Click **Start** (开始). You can pause (暂停), resume (继续), or reset (重置) the timer. Quitting the app (退出) cancels it.
4. Click **Preview Giant Cat** (预览巨大猫) to see the animation immediately. Press **Esc** or click **Close** (关闭 ×) in the upper-right corner to dismiss it.

### Interacting with the cat

| Action | What happens |
| --- | --- |
| Move the pointer near the idle cat | The cat plays the full paw-raise animation once. Move away and return to trigger it again. |
| Click the top of the head, cheeks, or chest | The cat closes its eyes and bows its head as hearts float up. Clicking elsewhere on the cat triggers a paw raise. |
| Hold for 0.32 seconds or drag more than 4 points | The cat is picked up. On release, it typically drops 118 points in about 0.45 seconds and bends its legs to land. The app remembers the landing position. |
| Right-click the cat | Choose sit, walk left, walk right, raise a paw, pet, or take a nap. |

When the pointer is away, the cat picks a random action after 9–23 seconds of idle time. Turn on **Sleep** (睡觉) in the menu bar to keep the cat asleep. Choose an action from the right-click menu to wake it.

### Animation and assets

The desktop cat plays the supplied frames directly. Each new action starts immediately, with no crossfades or interpolated frames. Rebuild and relaunch the app after changing assets.

| Asset | Purpose |
| --- | --- |
| [Assets/small/](Assets/small/) | `idle.gif` supplies the idle pose and slow blink, `click.gif` the paw raise, `walk.gif` both walking directions, and `sleep.gif` the sleeping pose. |
| [lift.png](Assets/lift.png) and [jump.png](Assets/jump.png) | Sprite sheets for pickup, carrying, and landing. [Tools/Poses.swift](Tools/Poses.swift) extracts the frames and exports `Assets/carry.gif`. |
| [2nd.mp4](Assets/giant/2nd.mp4) | Green-screen footage for the giant cat, 848 × 480 at 24 fps. |

At build time, [Tools/prepare.py](Tools/prepare.py) removes the green background from the small cat’s GIFs and preserves the originals. Use green or transparent backgrounds for replacements and avoid green on the subject.

The giant cat plays silently on the display containing the desktop cat. The app removes the green background during playback and lets clicks pass through transparent areas. The view zooms in as the cat lies down. The belly-up tail movement from about 7.5 seconds onward loops forward and backward. If you replace the video, adjust the loop start and green-screen settings in [Sources/Giant.swift](Sources/Giant.swift).

### Build and test

Install the Swift compiler, Python 3, and Pillow on macOS. Run these commands from the project root. The build script applies an ad hoc signature for local use.

```sh
./build.sh
open build/DeskPet.app
```

Run the countdown tests to check pause, resume, reset, elapsed deadlines, and duplicate triggers.

```sh
swiftc -module-cache-path build/cache Sources/Countdown.swift Tests/main.swift -o build/tests && build/tests
```

Run the smoke test to briefly display the desktop cat and a windowed giant cat. It checks interactions, transparency, and playback, then exports `build/motion-preview.gif` and `build/carry-preview.gif` before exiting.

```sh
build/DeskPet.app/Contents/MacOS/DeskPet --smoke-test
```

For manual testing, check rapid clicks through transparent areas, dragging across displays, disconnecting a secondary display, a timer expiring while the Mac sleeps, and resource usage during extended playback.
