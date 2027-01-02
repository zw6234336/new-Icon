import NewIconCore
import SwiftUI

struct MainContentView: View {
    @ObservedObject var viewModel: AppViewModel

    var body: some View {
        NavigationSplitView {
            SidebarView(viewModel: viewModel)
                .navigationSplitViewColumnWidth(min: 205, ideal: 224, max: 250)
        } detail: {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    switch viewModel.selectedTab {
                    case .overview:
                        OverviewView(viewModel: viewModel)
                    case .library:
                        IconLibraryView(viewModel: viewModel)
                    case .mappings:
                        MappingsView(viewModel: viewModel)
                    case .daemon:
                        DaemonLogsView(viewModel: viewModel)
                    case .settings:
                        SettingsView(viewModel: viewModel)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                if let toast = viewModel.toastMessage {
                    Text(toast)
                        .font(.callout)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(.ultraThickMaterial, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.primary.opacity(0.12), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
                        .padding(18)
                }
            }
        }
        .sheet(item: $viewModel.pickerTargetApp) { app in
            IconPickerSheet(viewModel: viewModel, targetApp: app)
        }
        .sheet(item: $viewModel.detailTargetApp) { app in
            AppDetailSheet(viewModel: viewModel, app: app)
        }
        .sheet(item: $viewModel.bindTargetLibraryItem) { item in
            BindAppSheet(viewModel: viewModel, libraryItem: item)
        }
        .sheet(item: $viewModel.editTargetLibraryItem) { item in
            EditLibraryItemSheet(viewModel: viewModel, item: item)
        }
        .alert("操作提示", isPresented: Binding(
            get: { viewModel.activeAlertMessage != nil },
            set: { if !$0 { viewModel.activeAlertMessage = nil } }
        )) {
            Button("确定") { viewModel.activeAlertMessage = nil }
        } message: {
            Text(viewModel.activeAlertMessage ?? "")
        }
        .alert("需要开启 macOS「App 管理」权限", isPresented: Binding(
            get: { viewModel.appManagementAlertMessage != nil },
            set: { if !$0 { viewModel.appManagementAlertMessage = nil } }
        )) {
            Button("打开系统设置（App 管理）") {
                viewModel.openAppManagementSettings()
                viewModel.appManagementAlertMessage = nil
            }
            Button("稍后再说", role: .cancel) {
                viewModel.appManagementAlertMessage = nil
            }
        } message: {
            Text(viewModel.appManagementAlertMessage ?? "")
        }
        .confirmationDialog(
            deleteDialogTitle,
            isPresented: Binding(
                get: { viewModel.deleteTargetLibraryItem != nil },
                set: { if !$0 { viewModel.deleteTargetLibraryItem = nil } }
            ),
            presenting: viewModel.deleteTargetLibraryItem
        ) { item in
            Button(viewModel.isActiveFallback(item) ? "知道了" : "确认删除", role: viewModel.isActiveFallback(item) ? .cancel : .destructive) {
                if !viewModel.isActiveFallback(item) {
                    viewModel.deleteLibraryItem(item)
                }
                viewModel.deleteTargetLibraryItem = nil
            }
            if !viewModel.isActiveFallback(item) {
                Button("取消", role: .cancel) {
                    viewModel.deleteTargetLibraryItem = nil
                }
            }
        } message: { item in
            if viewModel.isActiveFallback(item) {
                Text("当前图标「\(item.name)」正被设为全局统一兜底图标，请先将其他图标设为兜底后再删除。")
            } else {
                let refs = viewModel.referencedApps(for: item)
                if refs.isEmpty {
                    Text("确认从本地图标库删除「\(item.name)」？当前没有应用引用此图标。")
                } else {
                    let names = refs.map { $0.info.name }.joined(separator: "、")
                    let fbName = viewModel.fallbackItem?.name ?? "统一兜底图标"
                    Text("「\(item.name)」正被 \(refs.count) 个应用引用（\(names)）。删除后不会复原原应用图标，而是自动替换为当前统一兜底图标「\(fbName)」。")
                }
            }
        }
        .sheet(isPresented: $viewModel.showRestoreAllConfirm) {
            RestoreAllSheet(viewModel: viewModel)
        }
    }

    private var deleteDialogTitle: String {
        guard let item = viewModel.deleteTargetLibraryItem else { return "删除图标" }
        if viewModel.isActiveFallback(item) {
            return "无法删除当前统一兜底图标"
        }
        return viewModel.referencedApps(for: item).isEmpty ? "确认删除图标" : "删除并自动切换为统一兜底图标"
    }
}

struct SidebarView: View {
    @ObservedObject var viewModel: AppViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(nsImage: brandIconImage())
                    .resizable()
                    .frame(width: 34, height: 34)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 1) {
                    Text("NewIcon")
                        .font(.headline)
                    Text("macOS 第三方应用图标管理")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 10)

            List(NavigationTab.allCases, selection: $viewModel.selectedTab) { tab in
                HStack {
                    Label(tab.title, systemImage: tab.systemImage)
                    Spacer()
                    badgeView(for: tab)
                }
                .tag(tab)
            }
            .listStyle(.sidebar)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(viewModel.daemonStatus.loaded ? Color.green : Color.orange)
                        .frame(width: 8, height: 8)
                    Text(viewModel.daemonStatus.loaded ? "后台守护运行中" : "前台事件监听中")
                        .font(.caption.weight(.semibold))
                }
                Text("纯 FSEvents 驱动 · 已忽略系统应用: \(viewModel.ignoredSystemCount)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 10)
            .padding(.bottom, 10)
        }
    }

    @ViewBuilder
    private func badgeView(for tab: NavigationTab) -> some View {
        switch tab {
        case .overview:
            Text("\(viewModel.apps.count)")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
        case .library:
            Text("\(viewModel.libraryItems.count)")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
        case .mappings:
            Text("\(viewModel.mappingApps.count)")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
        case .daemon:
            if viewModel.pendingRecoveryCount > 0 {
                Text("\(viewModel.pendingRecoveryCount)")
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 1)
                    .background(Color.orange.opacity(0.2), in: Capsule())
                    .foregroundStyle(.orange)
            }
        case .settings:
            EmptyView()
        }
    }

    private func brandIconImage() -> NSImage {
        NSImage(data: BuiltinIcons.appIconPNGData(pixelSize: 128)) ?? NSImage()
    }
}
