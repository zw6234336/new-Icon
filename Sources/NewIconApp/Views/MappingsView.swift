import NewIconCore
import SwiftUI

struct MappingsView: View {
    @ObservedObject var viewModel: AppViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("本地映射管理")
                            .font(.title2.weight(.bold))
                        Text("只需维护「应用 - 图标」映射，替换方式由引擎自动判定（删除映射将自动切换为统一兜底图标）")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        Button("在 Finder 中定位") { viewModel.revealInFinder(viewModel.engine.paths.mappingsURL) }
                        Button("批量导入目录") { viewModel.batchImportDirectory() }
                        Button("保存并热重载") { viewModel.saveRawMappings() }
                            .buttonStyle(.borderedProminent)
                    }
                }

                if let error = viewModel.configError {
                    HStack {
                        Text("热重载失败（已保留旧有效配置）：\(error)")
                            .font(.caption)
                            .foregroundStyle(.red)
                        Spacer()
                        Button("重置为有效配置") { viewModel.resetRawMappingsDraft() }
                            .controlSize(.small)
                    }
                    .padding(10)
                    .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 9))
                }

                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("映射清单（\(viewModel.mappingApps.count) 条）")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Text("按 bundle_id 优先匹配")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    Divider()

                    if viewModel.mappingApps.isEmpty {
                        Text("暂无映射记录，请在「应用图标总览」拖拽绑定或前往「图标库」一键绑定。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(24)
                    } else {
                        ForEach(viewModel.mappingApps) { item in
                            HStack(spacing: 12) {
                                Toggle("", isOn: Binding(
                                    get: { item.enabled },
                                    set: { viewModel.toggleEnabled(for: item, enabled: $0) }
                                ))
                                .toggleStyle(.switch)
                                .labelsHidden()

                                VStack(alignment: .leading, spacing: 1) {
                                    Text(item.info.name)
                                        .font(.subheadline.weight(.medium))
                                    Text(item.info.bundleId)
                                        .font(.caption2.monospaced())
                                        .foregroundStyle(.secondary)
                                }
                                .frame(width: 190, alignment: .leading)

                                Text(item.iconRef)
                                    .font(.caption.monospaced())
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                Text(item.status.displayName)
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(Color.accentColor.opacity(0.12), in: Capsule())

                                Button("换图") { viewModel.pickerTargetApp = item }
                                    .controlSize(.small)
                                Button("删除", role: .destructive) { viewModel.removeMapping(item) }
                                    .controlSize(.small)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            Divider()
                        }
                    }
                }
                .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.primary.opacity(0.08), lineWidth: 1))

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("极简配置文件编辑（mappings.json）")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Button("刷新同步") { viewModel.resetRawMappingsDraft() }
                            .controlSize(.small)
                    }
                    Text("手写时只需填 bundle_id（或 app）+ icon 即可生效，enabled 省略默认 true；icon 支持 library://文件名 与外部本地绝对路径。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextEditor(text: $viewModel.rawMappingsJSON)
                        .font(.system(.caption, design: .monospaced))
                        .frame(minHeight: 220)
                        .padding(6)
                        .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.primary.opacity(0.14), lineWidth: 1))
                }
                .padding(14)
                .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.primary.opacity(0.08), lineWidth: 1))
            }
            .padding(18)
        }
    }
}
