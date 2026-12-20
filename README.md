# IINA Desktop Music

[中文](#chinese) · [English](#english)

<a name="chinese"></a>
## 中文

面向桌面曲库的 IINA 1.5.1 定制补丁。在启动页和迷你音乐窗口加入 **搜索歌曲、顺序播放、随机播放**。

- 搜索匹配文件名和本机 FLAC 的标题、歌手标签。回车保留结果，双击或点「播放所选」才播放。
- 从启动页选歌会载入完整曲库，从所选曲目开始。在已有歌单中搜歌会保留列表顺序。
- 顺序和随机按钮每次都重新读取桌面 `歌` 文件夹。可创建这个目录并放入自己的音频文件。

## 从源码构建

先按 [IINA v1.5.1 的构建说明](https://github.com/iina/iina/tree/v1.5.1#building) 准备完整 Xcode 和依赖。将本仓库的补丁复制或放在上游源码旁，执行：

```sh
git clone --depth 1 --branch v1.5.1 https://github.com/iina/iina.git upstream-iina
git -C upstream-iina apply --check ../desktop-music.patch
git -C upstream-iina apply ../desktop-music.patch
open upstream-iina/iina.xcodeproj
```

在 Xcode 构建 `iina` scheme。补丁使用独立的应用标识和设置目录，采用本地构建的签名配置。仓库提供源码补丁和许可证。

上游项目为 [IINA](https://github.com/iina/iina)，补丁沿用 GPL-3.0。IINA 和其图标属于上游项目。

---

<a name="english"></a>
## English

A patch for IINA 1.5.1 that adds **song search, sequential playback, and shuffle** to the welcome screen and mini music player for a desktop music library.

- Search matches filenames and local FLAC title and artist tags. Return keeps the results on screen; double-click a result or choose **Play Selected** to play it.
- Choosing a song from the welcome screen loads the whole library starting at that track. Searching an existing playlist preserves its order.
- Sequential and shuffle actions rescan the desktop folder named `歌` each time. Create it and add your own audio files.

### Build from source

Install the full Xcode distribution and dependencies following the [IINA 1.5.1 build guide](https://github.com/iina/iina/tree/v1.5.1#building). From a directory containing `desktop-music.patch`, run:

```sh
git clone --depth 1 --branch v1.5.1 https://github.com/iina/iina.git upstream-iina
git -C upstream-iina apply --check ../desktop-music.patch
git -C upstream-iina apply ../desktop-music.patch
open upstream-iina/iina.xcodeproj
```

Build the `iina` scheme in Xcode. The patch uses a separate app identifier and settings directory, with signing configured for local builds. This repository contains the patch and license. The patch follows GPL-3.0; [IINA](https://github.com/iina/iina) and its icons belong to the upstream project.

## IINA Play Key（独立 macOS 辅助工具 / Standalone macOS helper）

[中文说明](#play-key-zh) · [English instructions](#play-key-en)

<a name="play-key-zh"></a>
### 中文

没有其他播放器占用「正在播放」时，按键盘的播放键，工具会打乱本地曲库并把歌单交给 IINA 开始播放。已有媒体会话或无法判断时，按键会交还系统；工具不会在安装后自动开机运行。当前依赖已安装的 Atoll 来判断媒体会话，**不捆绑 Atoll 或其组件**。

1. 用 Xcode 命令行工具构建：`./play-key/build.sh`。将生成的 `IINA Play Key.app` 移到想保留的位置，手动打开，在「系统设置 → 隐私与安全性 → 辅助功能」授权它。
2. 默认读取 `~/Music` 直属音频文件并使用 `/Applications/IINA.app`。用下列命令自定义，改完需退出并重新打开工具：

   ```sh
   defaults write org.iinadesktopmusic.playkey MusicFolder -string "$HOME/Music"
   defaults write org.iinadesktopmusic.playkey IINAAppPath -string "/Applications/IINA.app"
   ```

3. Atoll 默认从 `/Applications/Atoll.app/Contents/Resources` 读取 adapter；非默认安装位置可用同一偏好域的 `AdapterResources` 修改。工具只在本机生成一个随机顺序的 M3U 文件，不上传歌曲或设置。不想拦截播放键时，退出助手或撤销辅助功能权限。移除时可删除构建的 app 和 `~/Library/Application Support/IINAPlayKey/shuffle.m3u8`。

<a name="play-key-en"></a>
### English

With no active Now Playing session, press the media Play key to build a shuffled playlist from a local folder and start it in IINA. When another session exists or the helper cannot determine the state, the key falls through to macOS. The helper runs only when manually started, unless you add it as a login item yourself. It requires an installed copy of Atoll to check session state; **Atoll and its components are not redistributed**.

1. Build with the Xcode command-line tools: `./play-key/build.sh`. Move the resulting `IINA Play Key.app` to a durable location, open it, and grant Accessibility permission in System Settings → Privacy & Security.
2. Defaults are direct audio files in `~/Music` and `/Applications/IINA.app`. Set your own paths as shown below, then quit and reopen the helper.

   ```sh
   defaults write org.iinadesktopmusic.playkey MusicFolder -string "$HOME/Music"
   defaults write org.iinadesktopmusic.playkey IINAAppPath -string "/Applications/IINA.app"
   ```

3. The helper looks for Atoll’s adapter in `/Applications/Atoll.app/Contents/Resources`; if Atoll is installed elsewhere, set `AdapterResources` in the same preferences domain. The shuffled M3U is written locally; songs and settings are not uploaded. To stop intercepting, quit the helper or revoke Accessibility permission. To uninstall, remove the built app and `~/Library/Application Support/IINAPlayKey/shuffle.m3u8`.
