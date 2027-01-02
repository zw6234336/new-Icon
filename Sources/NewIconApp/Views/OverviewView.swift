import AppKit
import NewIconCore
import SwiftUI
import UniformTypeIdentifiers

struct OverviewView: View {
    @ObservedObject var viewModel: AppViewModel

    private let columns = [GridItem(.adaptive(minimum: 270), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                headerBar
                if let err = viewModel.configError {
                    HStack {
                        Text("mappings.json 语法错误（已保留旧配置）：\(err)")
                            .font(.caption)
                            .foregroundStyle(.red)
                        Spacer()
                        Button("前往修复") { viewModel.selectedTab = .mappings }
                            .controlSize(.small)
                    }
                    .padding(10)
                    .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 9))
                }
                statsBar
                filterBar
                if viewModel.filteredApps.isEmpty {
                    emptyView
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(viewModel.filteredApps) { item in
                            AppItemCard(viewModel: viewModel, item: item)
                        }
                    }
                }
                Text("说明：已扫描本机全部第三方应用共 \(viewModel.apps.count) 项（其中 Dock 中 \(viewModel.dockAppsCount) 项），自动忽略 \(viewModel.ignoredSystemCount) 个 macOS 系统内置应用，绝不修改 /System/。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 8))
            }
            .padding(18)
        }
    }

    private var headerBar: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text("应用图标总览")
                    .font(.title2.weight(.bold))
                Text("扫描本机 /Applications 与 ~/Applications 全部第三方应用，支持拖放换图与无损替换")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 8) {
                Button("重新扫描") { viewModel.rescan() }
                Button("应用全部变更") { viewModel.applyAllPending() }
                    .buttonStyle(.borderedProminent)
                Button("全部一键还原", role: .destructive) { viewModel.showRestoreAllConfirm = true }
            }
        }
    }

    private var statsBar: some View {
        HStack(spacing: 10) {
            statTile("第三方总数", "\(viewModel.apps.count)", .primary)
            statTile("已生效/兜底", "\(viewModel.apps.filter { $0.status == .applied || $0.status == .fallbackApplied }.count)", .green)
            statTile("待应用", "\(viewModel.apps.filter { $0.status == .pendingApply }.count)", .blue)
            statTile("待恢复/授权", "\(viewModel.apps.filter { $0.status == .needsAuth || $0.status == .upgradedPending }.count)", .orange)
            statTile("应用失败", "\(viewModel.apps.filter { $0.status == .failed }.count)", .red)
        }
    }

    private func statTile(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.bold).monospacedDigit())
                .foregroundStyle(color)
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.primary.opacity(0.08), lineWidth: 1))
    }

    private var hasActiveFilter: Bool {
        !viewModel.searchText.isEmpty
            || viewModel.scopeFilter != "all"
            || viewModel.tierFilter != "all"
            || viewModel.statusFilter != "all"
    }

    private var filterBar: some View {
        HStack(spacing: 10) {
            TextField("搜索应用名、bundle_id 或路径", text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 230)

            Picker("范围", selection: $viewModel.scopeFilter) {
                Text("全部应用 (\(viewModel.apps.count))").tag("all")
                Text("仅看 Dock 中 (\(viewModel.dockAppsCount))").tag("dock")
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 250)

            Picker("权限", selection: $viewModel.tierFilter) {
                Text("全部").tag("all")
                Text("直接替换").tag("direct")
                Text("需管理员授权").tag("privileged")
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 240)

            Spacer()

            Picker("状态", selection: $viewModel.statusFilter) {
                Text("全部状态").tag("all")
                ForEach(AppStatus.allCases, id: \.rawValue) { status in
                    Text(status.displayName).tag(status.rawValue)
                }
            }
            .frame(width: 150)

            if hasActiveFilter {
                Button("重置筛选") {
                    viewModel.searchText = ""
                    viewModel.scopeFilter = "all"
                    viewModel.tierFilter = "all"
                    viewModel.statusFilter = "all"
                }
                .controlSize(.small)
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 10) {
            Image(systemName: "square.grid.2x2")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("没有匹配的第三方应用")
                .font(.headline)
            Text("可清空搜索条件或点击右上角「重新扫描」。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(44)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct AppItemCard: View {
    @ObservedObject var viewModel: AppViewModel
    let item: MergedAppItem
    @State private var isDropTargeted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 10) {
                HStack(spacing: 5) {
                    Image(nsImage: viewModel.originalIcon(for: item.info.appPath))
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 40, height: 40)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    if !item.iconRef.isEmpty, let preview = viewModel.customPreviewImage(for: item.iconRef) {
                        Image(nsImage: preview)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 40, height: 40)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                    } else {
                        RoundedRectangle(cornerRadius: 9)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4]))
                            .foregroundStyle(.secondary)
                            .frame(width: 40, height: 40)
                            .overlay(Text("换图").font(.caption2).foregroundStyle(.secondary))
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.info.name)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                    Text(item.info.bundleId)
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 5) {
                if item.info.presence.isInDock {
                    statusBadge(item.info.presence.displayName, color: .teal)
                }
                statusBadge(item.info.tier.displayName, color: item.info.tier == .direct ? .blue : .orange)
                statusBadge(item.status.displayName, color: colorForStatus(item.status))
                statusBadge("v\(item.info.bundleVersion)", color: .secondary)
            }

            Text(item.note)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .padding(7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 7))

            HStack(spacing: 6) {
                Spacer()
                Button("详情") { viewModel.detailTargetApp = item }
                    .controlSize(.small)
                Button("换图") { viewModel.pickerTargetApp = item }
                    .controlSize(.small)
                if item.status == .applied || item.status == .fallbackApplied {
                    Button("还原", role: .destructive) { viewModel.restoreSingle(item) }
                        .controlSize(.small)
                } else {
                    Button(item.status == .needsAuth ? "授权恢复" : "应用") {
                        viewModel.applySingle(item)
                    }
                    .controlSize(.small)
                    .buttonStyle(.borderedProminent)
                    .disabled(item.iconRef.isEmpty)
                }
            }
        }
        .padding(12)
        .background(
            isDropTargeted ? Color.accentColor.opacity(0.12) : Color(nsColor: .controlBackgroundColor),
            in: RoundedRectangle(cornerRadius: 12)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(cardBorderColor, lineWidth: cardBorderWidth)
        )
        .contextMenu {
            Button("更换图标") {
                viewModel.pickerTargetApp = item
            }
            if !item.iconRef.isEmpty && item.status != .applied {
                Button("立即应用") {
                    viewModel.applySingle(item)
                }
            }
            if item.status == .applied || item.status == .fallbackApplied {
                Button("显式还原默认图标", role: .destructive) {
                    viewModel.restoreSingle(item)
                }
            }
            Divider()
            Button("在 Finder 中定位应用") {
                viewModel.revealInFinder(URL(fileURLWithPath: item.info.appPath))
            }
            Button("复制 Bundle ID") {
                viewModel.copyText(item.info.bundleId, label: "Bundle ID")
            }
            Button("查看详情") {
                viewModel.detailTargetApp = item
            }
        }
        .onDrop(of: [.fileURL], isTargeted: $isDropTargeted) { providers in
            handleDrop(providers: providers)
        }
    }

    private var cardBorderColor: Color {
        if isDropTargeted {
            return .accentColor
        }
        switch item.status {
        case .applied:
            return Color.green.opacity(0.38)
        case .fallbackApplied:
            return Color.purple.opacity(0.38)
        default:
            return Color.primary.opacity(0.09)
        }
    }

    private var cardBorderWidth: CGFloat {
        if isDropTargeted {
            return 2
        }
        if item.status == .applied || item.status == .fallbackApplied {
            return 1.2
        }
        return 1
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        _ = provider.loadObject(ofClass: URL.self) { url, _ in
            guard let url else { return }
            Task { @MainActor in
                viewModel.importFilesToLibrary(urls: [url], bindToApp: item)
            }
        }
        return true
    }

    private func statusBadge(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(color.opacity(0.14), in: Capsule())
            .foregroundStyle(color)
    }

    private func colorForStatus(_ status: AppStatus) -> Color {
        switch status {
        case .applied: return .green
        case .fallbackApplied: return .purple
        case .pendingApply: return .blue
        case .upgradedPending, .needsAuth: return .orange
        case .failed: return .red
        case .unbound, .restored: return .secondary
        }
    }
}
