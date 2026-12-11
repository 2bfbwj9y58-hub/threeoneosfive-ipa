import SwiftUI

/// Tab "Aim FF VN": danh sách công tắc, bật là áp dụng patch, tắt là khôi phục.
struct AimFFVNView: View {
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var store: AimFFVNStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    statusRow
                }

                Section {
                    ForEach(AimFFVNPatchCatalog.all) { patch in
                        patchRow(patch)
                    }
                } header: {
                    Text(language.text("aim.section.patches"))
                } footer: {
                    Text(language.text("aim.section.patches_footer"))
                }

                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(AimFFVNPatchCatalog.gameBundleIdentifier)
                            .font(.caption.monospaced())
                            .foregroundStyle(.primary)
                        ForEach(AimFFVNPatchCatalog.all) { patch in
                            Text(patch.relativePath)
                                .font(.caption2.monospaced())
                                .foregroundStyle(.secondary)
                                .textSelection(.enabled)
                        }
                    }
                    .padding(.vertical, 3)
                } header: {
                    Text(language.text("aim.section.target"))
                } footer: {
                    Text(language.text("aim.section.target_footer"))
                }
            }
            .navigationTitle(language.text("aim.title"))
            .onAppear { store.refresh() }
            .refreshable { store.refresh() }
            .alert(item: $store.alert) { alert in
                Alert(
                    title: Text(language.text(alert.titleKey)),
                    message: Text(alert.message(language: language)),
                    dismissButton: .default(Text(language.text("common.ok")))
                )
            }
        }
    }

    private var statusRow: some View {
        HStack(spacing: 12) {
            Image(systemName: store.isGameInstalled ? "gamecontroller.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(store.isGameInstalled ? AppTheme.accent : Color.orange)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 3) {
                Text(language.text(store.isGameInstalled ? "aim.status.installed" : "aim.status.missing"))
                    .font(.body.weight(.semibold))
                Text(language.text("aim.status.detail"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if store.isBusy {
                ProgressView()
            }
        }
        .padding(.vertical, 3)
    }

    private func patchRow(_ patch: AimFFVNPatch) -> some View {
        Toggle(isOn: binding(for: patch)) {
            VStack(alignment: .leading, spacing: 4) {
                Text(language.text(patch.titleKey))
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(language.text(patch.detailKey))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(patch.replacementFilename)
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        }
        .disabled(store.isBusy || !store.isGameInstalled)
    }

    private func binding(for patch: AimFFVNPatch) -> Binding<Bool> {
        Binding(
            get: { store.isActive(patch) },
            set: { newValue in store.setEnabled(newValue, patch: patch) }
        )
    }
}
