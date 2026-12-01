# dolphin_darkos

dArkOS 掌机（RK3562 / NGP45HT，1024×768）上的 Dolphin Wii 定制版：在 **dolphin-emu 2506** 基础上加入手柄可直接操作的 OSD 设置菜单。

## 目录

| 路径 | 内容 |
|---|---|
| `darkos/patch/dolphin_darkos.patch` | 相对 dolphin-emu **tag 2506** 的完整改动（含 OSD 菜单、DRM 平台、VK_KHR_display 出屏、旋转支持） |
| `darkos/config/Wiimote.ini` | Wii 遥控器映射（evdev 后端），随镜像分发 |
| `darkos/prebuilt/dolphin-emu-nogui` | 已编译产物（aarch64，19 MB，GLIBC 2.38，无调试输出） |
| `darkos/scripts/build.sh` | 交叉构建脚本（Debian trixie chroot） |
| `darkos/scripts/dolphin.sh` | 设备启动器（含 Config 软链、Wiimote 模板、SDL 映射、killer_daemon 退出） |
| `darkos/scripts/ensure-config-link.sh` | 单独校正 `~/.local/share/dolphin-emu/Config` → `/roms[d]2/dolphin-emu` |

## 应用补丁

```bash
git clone --recursive --depth 1 --branch 2506 https://github.com/dolphin-emu/dolphin
cd dolphin
git apply darkos/patch/dolphin_darkos.patch
```

补丁只在 tag 2506 上验证过；其他版本需 `--fuzz` 或手工调整。

## 构建

```bash
cmake -B build -DENABLE_QT=OFF -DENABLE_NOGUI=ON -DENABLE_VULKAN=ON \
      -DENABLE_EGL=OFF -DENABLE_X11=OFF -DENABLE_EVDEV=ON -DENABLE_TESTS=OFF
ninja -C build dolphin-nogui
```

需要 `libevdev-dev`、`libudev-dev`、`libsdl2-dev`、`libvulkan-dev`。

## 设备侧部署

```bash
# 1. 二进制
cp dolphin-emu-nogui /opt/dolphin/dolphin-emu-nogui && chmod 0755 /opt/dolphin/dolphin-emu-nogui

# 2. 配置目录（2506 用 XDG 数据目录，移植版配置在 /roms/dolphin-emu）
sh darkos/scripts/ensure-config-link.sh
# 等价于：ln -sfn /roms/dolphin-emu ~/.local/share/dolphin-emu/Config
# 已写进 /usr/local/bin/dolphin.sh 开头（首启/每次启动都会校正）

# 3. Wii 映射
cp darkos/config/Wiimote.ini /roms/dolphin-emu/Wiimote.ini

# 4. 必须以 ark 身份运行，且先停 ES（否则拿不到 DRM）
sudo systemctl stop emulationstation
VK_ICD_FILENAMES=/opt/malisx2/malisx2.json dolphin-emu-nogui -p drm -v Vulkan -e game.wbfs
```

## OSD 菜单

`HOME` 键开关，卡片式居中显示，A 确认 / B 返回，中英切换（`osd_lang.txt` 记 `zh` 或 `en`）。

页面：画面设置、增强设置、Hack 设置、声音设置、模拟设置。

打开菜单时会把模拟遥控器置为「未连接」，游戏自然停住；关闭后恢复。暂停核心会导致 OSD 停止绘制，因此不用 `Core::SetState(Paused)`。

## 按键映射（evdev 后端）

| 手柄 | Wii |
|---|---|
| A | 2（跳） |
| B | 1（冲刺） |
| X | A |
| Y | B |
| Start | + |
| Select | − |
| 十字键 | 十字键 |

## 已知问题

- 左摇杆未并入方向：Dolphin 的 `+` 组合表达式（`DPAD_UP + Axis 1-`）会让整条绑定失效，需要另做运行时注入
- 内部分辨率未进菜单：2506 已把它从配置层移出
- `Config` 软链需手工建立，尚未写进 `dolphin.sh`
