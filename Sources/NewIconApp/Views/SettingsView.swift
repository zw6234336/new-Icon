import NewIconCore
import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: AppViewModel

    var body: some View {
        Form {
            Section("目录位置") {
                LabeledContent("配置与备份目录") {
                    HStack {
                        Text(viewModel.engine.paths.baseDirectory.path)
                            .font(.caption.monospaced())
                            .textSelection(.enabled)
                        Button("打开") { viewModel.revealInFinder(viewModel.engine.paths.baseDirectory) }
                    }
                }
                LabeledContent("本地图标库") {
                    HStack {
                        Text(viewModel.engine.paths.iconLibraryDirectory.path)
                            .font(.caption.monospaced())
                            .textSelection(.enabled)
                        Button("打开") { viewModel.revealInFinder(viewModel.engine.paths.iconLibraryDirectory) }
                    }
                }
            }

            Section("运行与守护参数（settings.json，无定时轮询）") {
                Toggle("启用 FSEvents 实时监听应用升级", isOn: Binding(
                    get: { viewModel.settings.autoWatch },
                    set: { value in
                        var next = viewModel.settings
                        next.autoWatch = value
                        viewModel.updateSettings(next)
                    }
                ))
                Toggle("开机自启后台守护（LaunchAgent）", isOn: Binding(
                    get: { viewModel.daemonStatus.installed },
                    set: { viewModel.toggleLaunchAgent($0) }
                ))
                Stepper("升级防抖秒数：\(viewModel.settings.debounceSeconds) 秒", value: Binding(
                    get: { viewModel.settings.debounceSeconds },
                    set: { value in
                        var next = viewModel.settings
                        next.debounceSeconds = value
                        viewModel.updateSettings(next)
                    }
                ), in: 1...30)
                Toggle("批量操作后合并刷新一次 Dock", isOn: Binding(
                    get: { viewModel.settings.autoRestartDock },
                    set: { value in
                        var next = viewModel.settings
                        next.autoRestartDock = value
                        viewModel.updateSettings(next)
                    }
                ))
                Picker("root:wheel 应用升级恢复策略", selection: Binding(
                    get: { viewModel.settings.privilegedAutoMode },
                    set: { value in
                        var next = viewModel.settings
                        next.privilegedAutoMode = value
                        viewModel.updateSettings(next)
                    }
                )) {
                    ForEach(PrivilegedAutoMode.allCases, id: \.rawValue) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
            }

            Section("备份、缓存与系统边界") {
                LabeledContent("已记录原始备份条目") {
                    Text("\(viewModel.engine.backupsDoc.entries.count) 项").monospacedDigit()
                }
                LabeledContent("转换缓存占用") {
                    HStack {
                        Text(viewModel.cacheSizeText).monospacedDigit()
                        Button("清理缓存") { viewModel.clearCache() }
                    }
                }
                LabeledContent("macOS「App 管理」权限") {
                    HStack(spacing: 8) {
                        Text("替换经公证的第三方应用图标必需")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button("打开系统设置") { viewModel.openAppManagementSettings() }
                    }
                }
                LabeledContent("系统保护") {
                    Text("绝不修改 /System/ 与 com.apple.dock.plist（已忽略 \(viewModel.ignoredSystemCount) 个系统应用）")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Button("恢复缺失内置图标") { viewModel.restoreBuiltinIcons() }
                    Spacer()
                    Button("全部一键还原默认图标", role: .destructive) { viewModel.showRestoreAllConfirm = true }
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("设置与备份还原")
    }
}
