import NewIconCore
import SwiftUI

struct IconPickerSheet: View {
    @ObservedObject var viewModel: AppViewModel
    let targetApp: MergedAppItem
    @Environment(\.dismiss) private var dismiss
    @State private var selectedItemId: String = ""

    private let columns = [GridItem(.adaptive(minimum: 90), spacing: 10)]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("更换图标：\(targetApp.info.name)")
                .font(.headline)
            Text("直接从内置图标库挑选（共 \(viewModel.libraryItems.count) 张），或选择本地新图自动入库。")
                .font(.caption)
                .foregroundStyle(.secondary)

            ScrollView {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(viewModel.libraryItems) { item in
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

            HStack {
                Button("选择本地图片并入库") {
                    viewModel.openImportPanel(multiple: false, bindToApp: targetApp)
                    dismiss()
                }
                Spacer()
                Button("取消") { dismiss() }
                Button("绑定并应用") {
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
        .frame(width: 500)
        .onAppear {
            selectedItemId = viewModel.libraryItems.first?.id ?? ""
        }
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

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("将「\(libraryItem.name)」绑定到应用")
                .font(.headline)
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(viewModel.apps) { app in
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
        .frame(width: 500)
    }
}

struct EditLibraryItemSheet: View {
    @ObservedObject var viewModel: AppViewModel
    let item: IconLibraryItem
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var group: String = "极简"

    private let groups = ["AI", "办公", "开发", "运维", "极简", "深海", "暖色", "纸感", "用户导入"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("编辑图标")
                .font(.headline)
            TextField("图标名称", text: $name)
                .textFieldStyle(.roundedBorder)
            Picker("分组", selection: $group) {
                ForEach(groups, id: \.self) { g in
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
            group = groups.contains(item.group) ? item.group : "用户导入"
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
