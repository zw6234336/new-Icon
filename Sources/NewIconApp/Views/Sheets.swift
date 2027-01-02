import NewIconCore
import SwiftUI

struct IconPickerSheet: View {
    @ObservedObject var viewModel: AppViewModel
    let targetApp: MergedAppItem
    @Environment(\.dismiss) private var dismiss
    @State private var selectedItemId: String = ""
    @State private var searchText: String = ""
    @State private var selectedGroup: String = "all"

    private let columns = [GridItem(.adaptive(minimum: 92), spacing: 10)]

    private var filterGroups: [String] {
        ["all", "recommended"] + viewModel.availableLibraryGroups.filter { viewModel.libraryCount(inGroup: $0) > 0 }
    }

    private var visibleItems: [IconLibraryItem] {
        let base: [IconLibraryItem]
        if selectedGroup == "all" {
            base = viewModel.libraryItems
        } else if selectedGroup == "recommended" {
            base = viewModel.recommendedLibraryItems(for: targetApp)
        } else {
            base = viewModel.libraryItems.filter { $0.group == selectedGroup }
        }
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return base }
        return base.filter {
            $0.name.lowercased().contains(q)
                || $0.filename.lowercased().contains(q)
                || $0.group.lowercased().contains(q)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("更换图标：\(targetApp.info.name)")
                .font(.headline)
            Text("直接从图标库挑选（共 \(viewModel.libraryItems.count) 张），支持智能推荐与本地图片或 .app 导入。")
                .font(.caption)
                .foregroundStyle(.secondary)

            TextField("搜索图标名称或分组", text: $searchText)
                .textFieldStyle(.roundedBorder)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(filterGroups, id: \.self) { group in
                        let isSelected = selectedGroup == group
                        Button {
                            selectedGroup = group
                        } label: {
                            Text(groupLabel(group))
                                .font(.caption.weight(isSelected ? .semibold : .regular))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(
                                    isSelected ? Color.accentColor : Color.primary.opacity(0.06),
                                    in: Capsule()
                                )
                                .foregroundStyle(isSelected ? Color.white : Color.primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if visibleItems.isEmpty {
                Text("当前筛选条件下没有匹配的图标。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 240, maxHeight: 340)
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(visibleItems) { item in
                            Button {
                                selectedItemId = item.id
                            } label: {
                                VStack(spacing: 5) {
                                    if let img = viewModel.libraryPreviewImage(for: item) {
                                        Image(nsImage: img)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: 52, height: 52)
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                    }
                                    Text(item.name)
                                        .font(.caption2)
                                        .lineLimit(1)
                                }
                                .padding(6)
                                .frame(maxWidth: .infinity)
                                .background(
                                    selectedItemId == item.id ? Color.accentColor.opacity(0.16) : Color.primary.opacity(0.04),
                                    in: RoundedRectangle(cornerRadius: 10)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(selectedItemId == item.id ? Color.accentColor : Color.clear, lineWidth: 2)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(minHeight: 240, maxHeight: 340)
            }

            HStack {
                Button("从本地图片或 .app 导入") {
                    viewModel.openImportPanel(multiple: false, bindToApp: targetApp)
                    dismiss()
                }
                Spacer()
                Button("取消") { dismiss() }
                Button("仅绑定") {
                    if let selected = viewModel.libraryItems.first(where: { $0.id == selectedItemId }) {
                        viewModel.bindAndOptionallyApply(app: targetApp, iconRef: selected.referenceURI, applyImmediately: false)
                    }
                    dismiss()
                }
                .disabled(selectedItemId.isEmpty)
                Button("绑定并立即应用") {
                    if let selected = viewModel.libraryItems.first(where: { $0.id == selectedItemId }) {
                        viewModel.bindAndOptionallyApply(app: targetApp, iconRef: selected.referenceURI, applyImmediately: true)
                    }
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(selectedItemId.isEmpty)
            }
        }
        .padding(18)
        .frame(width: 640)
        .onAppear {
            if !targetApp.iconRef.isEmpty,
               let bound = viewModel.engine.library.item(forRef: targetApp.iconRef) {
                selectedItemId = bound.id
            } else {
                selectedItemId = visibleItems.first?.id ?? ""
            }
        }
    }

    private func groupLabel(_ group: String) -> String {
        if group == "all" {
            return "全部"
        }
        if group == "recommended" {
            return "智能推荐"
        }
        return group
    }
}

struct AppDetailSheet: View {
    @ObservedObject var viewModel: AppViewModel
    let app: MergedAppItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(nsImage: viewModel.originalIcon(for: app.info.appPath))
                    .resizable()
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 2) {
                    Text(app.info.name).font(.title3.weight(.bold))
                    Text("\(app.info.tier.displayName) · \(app.status.displayName)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Divider()
            detailRow("Bundle ID", app.info.bundleId)
            detailRow("应用路径", app.info.appPath)
            detailRow("属主", app.info.owner)
            detailRow("版本", "v\(app.info.bundleVersion)")
            detailRow("自动识别方式", app.info.tier.autoDetectDescription)
            detailRow("绑定图标引用", app.iconRef.isEmpty ? "未绑定" : app.iconRef)
            detailRow("状态说明", app.note)
            Divider()
            HStack {
                Spacer()
                Button("关闭") { dismiss() }
                Button("更换图标") {
                    dismiss()
                    viewModel.pickerTargetApp = app
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(18)
        .frame(width: 500)
    }

    private func detailRow(_ key: String, _ val: String) -> some View {
        HStack(alignment: .top) {
            Text(key)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 100, alignment: .leading)
            Text(val)
                .font(.caption.monospaced())
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct BindAppSheet: View {
    @ObservedObject var viewModel: AppViewModel
    let libraryItem: IconLibraryItem
    @Environment(\.dismiss) private var dismiss
    @State private var selectedIds = Set<String>()
    @State private var applyNow = true
    @State private var searchText: String = ""
    @State private var dockOnly: Bool = false

    private var filteredApps: [MergedAppItem] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return viewModel.apps.filter { app in
            if dockOnly && !app.info.presence.isInDock {
                return false
            }
            if !q.isEmpty {
                return app.info.name.lowercased().contains(q)
                    || app.info.bundleId.lowercased().contains(q)
            }
            return true
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("将「\(libraryItem.name)」绑定到应用")
                .font(.headline)

            HStack(spacing: 10) {
                TextField("搜索应用名称或 Bundle ID", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                Toggle("仅看 Dock 中", isOn: $dockOnly)
                    .toggleStyle(.checkbox)
            }

            HStack(spacing: 8) {
                Button("全选当前结果") {
                    selectedIds.formUnion(filteredApps.map(\.id))
                }
                .controlSize(.small)
                .disabled(filteredApps.isEmpty)

                Button("清空选择") {
                    selectedIds.removeAll()
                }
                .controlSize(.small)
                .disabled(selectedIds.isEmpty)

                Spacer()

                Text("已选 \(selectedIds.count) 项")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ScrollView {
                VStack(spacing: 6) {
                    ForEach(filteredApps) { app in
                        Toggle(isOn: Binding(
                            get: { selectedIds.contains(app.id) },
                            set: { on in
                                if on { selectedIds.insert(app.id) } else { selectedIds.remove(app.id) }
                            }
                        )) {
                            HStack {
                                Image(nsImage: viewModel.originalIcon(for: app.info.appPath))
                                    .resizable()
                                    .frame(width: 22, height: 22)
                                Text(app.info.name)
                                Text(app.info.bundleId)
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(app.info.tier.displayName)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .toggleStyle(.checkbox)
                        .padding(6)
                        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 7))
                    }
                }
            }
            .frame(height: 260)

            Toggle("绑定后立即应用到 Dock", isOn: $applyNow)

            HStack {
                Spacer()
                Button("取消") { dismiss() }
                Button("确认绑定") {
                    let chosen = viewModel.apps.filter { selectedIds.contains($0.id) }
                    viewModel.bindLibraryItem(libraryItem, toApps: chosen, applyNow: applyNow)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(selectedIds.isEmpty)
            }
        }
        .padding(18)
        .frame(width: 560)
    }
}

struct EditLibraryItemSheet: View {
    @ObservedObject var viewModel: AppViewModel
    let item: IconLibraryItem
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var group: String = "极简"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("编辑图标")
                .font(.headline)
            TextField("图标名称", text: $name)
                .textFieldStyle(.roundedBorder)
            Picker("分组", selection: $group) {
                ForEach(viewModel.availableLibraryGroups, id: \.self) { g in
                    Text(g).tag(g)
                }
            }
            HStack {
                Spacer()
                Button("取消") { dismiss() }
                Button("保存") {
                    viewModel.saveLibraryMetadata(item: item, name: name, group: group)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(18)
        .frame(width: 380)
        .onAppear {
            name = item.name
            let available = viewModel.availableLibraryGroups
            group = available.contains(item.group) ? item.group : (available.contains("用户导入") ? "用户导入" : (available.first ?? "极简"))
        }
    }
}

struct RestoreAllSheet: View {
    @ObservedObject var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("确认全部一键还原")
                .font(.headline)
            Text("将清除受管第三方应用的自定义图标，恢复其默认外观，不影响系统应用与 Dock 排序。")
                .font(.callout)
                .foregroundStyle(.secondary)
            Toggle("保留 mappings.json 中的绑定关系（仅置为停用）", isOn: $viewModel.keepRulesOnRestoreAll)
            HStack {
                Spacer()
                Button("取消") { dismiss() }
                Button("确认全部还原", role: .destructive) {
                    viewModel.restoreAll()
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(18)
        .frame(width: 440)
    }
}
