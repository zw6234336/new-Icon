import NewIconCore
import SwiftUI
import UniformTypeIdentifiers

struct IconLibraryView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var isDropTargeted = false

    private let columns = [GridItem(.adaptive(minimum: 220), spacing: 12)]
    private var groups: [String] {
        ["all"] + viewModel.availableLibraryGroups
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                headerBar
                fallbackBanner
                dropZone
                filterBar
                if viewModel.filteredLibraryItems.isEmpty {
                    Text("没有匹配的图标，请调整筛选或拖入本地图片导入。")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(40)
                        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(viewModel.filteredLibraryItems) { item in
                            libraryCard(item)
                        }
                    }
                }
            }
            .padding(18)
        }
    }

    private var headerBar: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text("图标库")
                    .font(.title2.weight(.bold))
                Text("内置 \(BuiltinIcons.allDefinitions.count) 套高清图标（涵盖 AI / 办公 / 开发 / 运维与极简风格），所有导入素材统一托管至 icon-library/ 防止断链")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 8) {
                Button("打开目录") { viewModel.revealInFinder(viewModel.engine.paths.iconLibraryDirectory) }
                Button("恢复内置素材") { viewModel.restoreBuiltinIcons() }
                Button("导入本地图标") { viewModel.openImportPanel(multiple: true) }
                    .buttonStyle(.borderedProminent)
            }
        }
    }

    @ViewBuilder
    private var fallbackBanner: some View {
        if let fb = viewModel.fallbackItem {
            HStack(spacing: 12) {
                if let img = viewModel.libraryPreviewImage(for: fb) {
                    Image(nsImage: img)
                        .resizable()
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("全局统一兜底图标：\(fb.name)")
                            .font(.subheadline.weight(.semibold))
                        Text("当前兜底")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Color.purple.opacity(0.16), in: Capsule())
                            .foregroundStyle(.purple)
                    }
                    Text("当图标源文件失效、删除已引用图标或删除映射时，不复原原应用图标，而是自动替换为本图标（当前受兜底应用：\(viewModel.fallbackAppsCount) 个）。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(fb.referenceURI)
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .background(Color.purple.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.purple.opacity(0.3), lineWidth: 1))
        }
    }

    private var dropZone: some View {
        HStack {
            Image(systemName: "tray.and.arrow.down")
                .font(.title3)
                .foregroundStyle(isDropTargeted ? Color.accentColor : .secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text("拖放图标文件到此处入库，或点击选择多张本地图片")
                    .font(.subheadline.weight(.medium))
                Text("支持 .icns / .png / .jpg / .webp / .app")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("选择文件") { viewModel.openImportPanel(multiple: true) }
        }
        .padding(14)
        .background(isDropTargeted ? Color.accentColor.opacity(0.1) : Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                .foregroundStyle(isDropTargeted ? Color.accentColor : Color.primary.opacity(0.2))
        )
        .onDrop(of: [.fileURL], isTargeted: $isDropTargeted) { providers in
            handleDrop(providers: providers)
        }
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        let fileProviders = providers.filter { $0.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) }
        guard !fileProviders.isEmpty else { return false }
        let collector = DroppedURLCollector()
        let group = DispatchGroup()
        for provider in fileProviders {
            group.enter()
            _ = provider.loadObject(ofClass: URL.self) { url, _ in
                if let url {
                    collector.append(url)
                }
                group.leave()
            }
        }
        group.notify(queue: .main) {
            let collected = collector.values()
            guard !collected.isEmpty else { return }
            Task { @MainActor in
                viewModel.importFilesToLibrary(urls: collected)
            }
        }
        return true
    }

    private var filterBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                TextField("搜索名称、文件名或分组", text: $viewModel.librarySearch)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 260)

                Spacer()

                Picker("引用", selection: $viewModel.libraryUsageFilter) {
                    Text("全部引用状态").tag("all")
                    Text("仅看已引用").tag("used")
                    Text("仅看未使用").tag("unused")
                }
                .frame(width: 145)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(groups, id: \.self) { group in
                        let isSelected = viewModel.libraryGroup == group
                        let count = viewModel.libraryCount(inGroup: group)
                        let label = group == "all" ? "全部 (\(count))" : "\(group) (\(count))"
                        Button {
                            viewModel.libraryGroup = group
                        } label: {
                            Text(label)
                                .font(.caption.weight(isSelected ? .semibold : .regular))
                                .padding(.horizontal, 11)
                                .padding(.vertical, 5)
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
        }
    }

    private func libraryCard(_ item: IconLibraryItem) -> some View {
        let isFallback = viewModel.isActiveFallback(item)
        let refs = viewModel.referencedApps(for: item)
        let refText = isFallback
            ? (viewModel.fallbackAppsCount > 0 ? "兜底生效中：\(viewModel.fallbackAppsCount) 个应用" : "当前设为全局统一兜底图标")
            : (refs.isEmpty ? "当前未被任何应用引用" : "已绑定：\(refs.map { $0.info.name }.joined(separator: "、"))")

        return VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 10) {
                if let img = viewModel.libraryPreviewImage(for: item) {
                    Image(nsImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 11))
                } else {
                    RoundedRectangle(cornerRadius: 11)
                        .fill(Color.primary.opacity(0.08))
                        .frame(width: 48, height: 48)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                    Text(item.filename)
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    HStack(spacing: 4) {
                        if isFallback {
                            tinyTag("兜底", .purple)
                        }
                        if item.isBuiltin {
                            tinyTag("内置", .blue)
                        }
                        tinyTag(item.group, .secondary)
                    }
                }
                Spacer(minLength: 0)
            }

            Text(refText)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .padding(6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 7))

            HStack(spacing: 5) {
                Spacer()
                if !isFallback {
                    Button("设为兜底") { viewModel.setFallbackIcon(item) }
                        .controlSize(.small)
                }
                Button("绑定") { viewModel.bindTargetLibraryItem = item }
                    .controlSize(.small)
                    .buttonStyle(.borderedProminent)
                Button("编辑") { viewModel.editTargetLibraryItem = item }
                    .controlSize(.small)
                Button("删除", role: .destructive) { viewModel.deleteTargetLibraryItem = item }
                    .controlSize(.small)
            }
        }
        .padding(11)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isFallback ? Color.purple.opacity(0.45) : Color.primary.opacity(0.09), lineWidth: 1)
        )
    }

    private func tinyTag(_ text: String, _ color: Color) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 1)
            .background(color.opacity(0.14), in: Capsule())
            .foregroundStyle(color)
    }
}

private final class DroppedURLCollector: @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [URL] = []

    func append(_ url: URL) {
        lock.lock()
        storage.append(url)
        lock.unlock()
    }

    func values() -> [URL] {
        lock.lock()
        defer { lock.unlock() }
        return storage
    }
}
