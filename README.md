# NewIcon

macOS 第三方应用图标自动更换服务（原生 Swift 6 + SwiftUI + AppKit）。

## 核心特性

- 扫描 `/Applications` 与 `~/Applications` 下的全部第三方应用，只读读取 `~/Library/Preferences/com.apple.dock.plist` 作为 Dock 角标与筛选注解；自动忽略 macOS 系统内置应用，绝不修改 `/System/` 或 `com.apple.dock.plist`。
- 两层纯无损直写引擎（用户属主直接 `NSWorkspace.setIcon`，`root:wheel` 合并单次管理员授权），不破坏代码签名。
- 内置 60 套高清图标资源（覆盖 AI、开发、办公、运维、设计创意、影音娱乐、系统工具、社交通讯、极简、深海、暖色、纸感 12 个分组），首启自动导入并在升级后按 SHA-256 自动同步至 `~/Library/Application Support/NewIcon/icon-library/`（保留用户导入图标）；支持拖放/多选导入图片及直接从 `.app` 应用包提取 512x512 PNG 图标。
- 智能图标推荐与预览缓存：按应用名称与 Bundle ID 自动推荐匹配分组，并在图标选择器、绑定列表与总览卡片中提供搜索筛选与内存图片缓存，避免滚动时重复解码磁盘 PNG。
- 全局「统一兜底图标」：源文件失效、删除已引用图标或删除映射时自动切换为统一兜底图标（不复原默认图标）；当前兜底图标禁止直接删除。
- 极简 `mappings.json` 双向热同步，语法错误时保留旧配置继续守护。
- 纯 `FSEvents` 内核事件驱动后台守护（`LaunchAgent`），零定时轮询，应用升级重置后自动恢复。

## 构建与运行

```bash
bash scripts/bundle-app.sh
open dist/NewIcon.app
```

## 打包安装包

```bash
bash scripts/package-installer.sh
```

执行后在 `dist/` 生成：

- `NewIcon-<version>-<arch>.dmg`（拖拽安装镜像）
- `NewIcon-<version>-<arch>.pkg`（标准 macOS 安装器，默认安装至 `/Applications/NewIcon.app`）
- `SHA256SUMS.txt`（安装包校验值）

## 测试

```bash
swift test
./.build/release/new-icon-cli scan
```
