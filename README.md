# NewIcon

macOS 第三方 Dock 应用图标自动更换服务（原生 Swift 6 + SwiftUI + AppKit）。

## 核心特性

- 只读解析 `~/Library/Preferences/com.apple.dock.plist`，自动忽略 macOS 系统内置应用，绝不修改 `/System/` 或 `com.apple.dock.plist`。
- 两层纯无损直写引擎（用户属主直接 `NSWorkspace.setIcon`，`root:wheel` 合并单次管理员授权），不破坏代码签名。
- 内置 11 套高清渐变图标资源，首启自动导入 `~/Library/Application Support/NewIcon/icon-library/`，支持拖放/多选导入、分组搜索、引用查看、一键设为兜底与绑定到应用。
- 全局「统一兜底图标」：源文件失效、删除已引用图标或删除映射时自动切换为统一兜底图标（不复原默认图标）；当前兜底图标禁止直接删除。
- 极简 `mappings.json` 双向热同步，语法错误时保留旧配置继续守护。
- 纯 `FSEvents` 内核事件驱动后台守护（`LaunchAgent`），零定时轮询，应用升级重置后自动恢复。

## 构建与运行

```bash
bash scripts/bundle-app.sh
open dist/NewIcon.app
```

## 测试

```bash
swift test
./.build/release/new-icon-cli scan
```
