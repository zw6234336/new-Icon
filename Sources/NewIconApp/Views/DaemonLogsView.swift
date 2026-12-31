import NewIconCore
import SwiftUI

struct DaemonLogsView: View {
    @ObservedObject var viewModel: AppViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("自动守护与日志")
                            .font(.title2.weight(.bold))
                        Text("纯 macOS 内核 FSEvents 事件驱动（无定时轮询），仅在应用升级或配置变更时唤醒")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        Button(viewModel.daemonStatus.installed ? "卸载开机守护" : "安装开机守护") {
                            viewModel.toggleLaunchAgent(!viewModel.daemonStatus.installed)
                        }
                        Button("立即检查一次") { viewModel.runManualCheck() }
                            .buttonStyle(.borderedProminent)
                    }
                }

                HStack(spacing: 10) {
                    card("守护状态", viewModel.daemonStatus.loaded ? "运行中" : "未加载", viewModel.daemonStatus.loaded ? .green : .orange)
                    card("进程 PID", viewModel.daemonStatus.pid.map(String.init) ?? "-", .primary)
                    card("触发模式", "纯事件驱动 / 无轮询", .blue)
                    card("防抖秒数", "\(viewModel.settings.debounceSeconds) 秒", .primary)
                }

                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("执行与自动恢复日志（events.jsonl）")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Picker("筛选", selection: $viewModel.logFilter) {
                            Text("全部").tag("all")
                            Text("升级自动恢复").tag("auto_restore")
                            Text("应用").tag("apply")
                            Text("还原").tag("restore")
                            Text("配置重载").tag("config_reload")
                            Text("失败").tag("failed")
                        }
                        .pickerStyle(.segmented)
                        .frame(maxWidth: 420)
                    }
                    .padding(12)
                    Divider()

                    if viewModel.filteredLogs.isEmpty {
                        Text("暂无日志记录。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(28)
                    } else {
                        ForEach(viewModel.filteredLogs) { entry in
                            HStack(alignment: .top, spacing: 10) {
                                Text(String(entry.timestamp.prefix(19)).replacingOccurrences(of: "T", with: " "))
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(.secondary)
                                    .frame(width: 132, alignment: .leading)
                                Text(entry.appName)
                                    .font(.caption.weight(.semibold))
                                    .frame(width: 120, alignment: .leading)
                                Text(entry.trigger)
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(.secondary)
                                    .frame(width: 82, alignment: .leading)
                                Text(entry.result)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(colorForResult(entry.result))
                                    .frame(width: 68, alignment: .leading)
                                Text(entry.message)
                                    .font(.caption)
                                    .foregroundStyle(.primary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            Divider()
                        }
                    }
                }
                .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.primary.opacity(0.08), lineWidth: 1))
            }
            .padding(18)
        }
    }

    private func card(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.headline).foregroundStyle(color)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.primary.opacity(0.08), lineWidth: 1))
    }

    private func colorForResult(_ result: String) -> Color {
        switch result {
        case "success": return .green
        case "needs_auth", "warn": return .orange
        case "failed": return .red
        default: return .secondary
        }
    }
}
