import Foundation

/// Một công tắc trong tab "Aim FF VN".
///
/// Mỗi công tắc = 1 patch có `id` cố định, chạy trên engine patch sẵn có của app:
/// sao lưu file gốc → ghi file thay thế → tắt công tắc thì khôi phục lại file gốc.
struct AimFFVNPatch: Identifiable {
    enum PayloadKey {
        case avatarAssetBundle
    }

    let id: UUID
    let titleKey: String
    let detailKey: String
    let relativePath: String
    let replacementFilename: String
    let payloadKey: PayloadKey

    var bundleIdentifier: String { AimFFVNPatchCatalog.gameBundleIdentifier }

    func payloadData() -> Data? {
        switch payloadKey {
        case .avatarAssetBundle:
            return AimFFVNAssetPayload.avatarAssetBundle
        }
    }

    func makeProject() -> PatchProject? {
        guard let data = payloadData(), !data.isEmpty else { return nil }
        let now = Date()
        return PatchProject(
            id: id,
            name: "Aim FF VN · \(replacementFilename)",
            author: "TQD",
            isPrivate: false,
            createdAt: now,
            updatedAt: now,
            bundleIdentifiers: [bundleIdentifier],
            directories: [],
            rules: [
                PatchRule(
                    bundleID: bundleIdentifier,
                    relativePath: relativePath,
                    replacementFilename: replacementFilename,
                    replacementData: data
                )
            ]
        )
    }
}

enum AimFFVNPatchCatalog {
    /// Bundle id của Free Fire Việt Nam trên iOS.
    static let gameBundleIdentifier = "com.garena.ffvn"

    static let avatarAsset = AimFFVNPatch(
        id: UUID(uuidString: "8F2C1A64-3B7E-4C19-9C2D-5A1B7E3D9F01")!,
        titleKey: "aim.toggle.avatar.title",
        detailKey: "aim.toggle.avatar.detail",
        relativePath: "Documents/contentcache/Compulsory/ios/gameassetbundles/avatar/"
            + "assetindexer.U6Zffc4YIR3DslNj3cXvYGAqz58=",
        replacementFilename: "assetindexer.U6Zffc4YIR3DslNj3cXvYGAqz58=",
        payloadKey: .avatarAssetBundle
    )

    static let all: [AimFFVNPatch] = [avatarAsset]
}

@MainActor
final class AimFFVNStore: ObservableObject {
    @Published private(set) var activePatchIDs: Set<UUID> = []
    @Published private(set) var busyPatchID: UUID?
    @Published private(set) var isGameInstalled = false
    @Published var alert: PatchStoreAlert?

    var isBusy: Bool { busyPatchID != nil }

    func isActive(_ patch: AimFFVNPatch) -> Bool {
        activePatchIDs.contains(patch.id)
    }

    func refresh() {
        Task.detached(priority: .userInitiated) { [weak self] in
            let installed = ContainerStore.resolveAppContainerPath(
                bundleID: AimFFVNPatchCatalog.gameBundleIdentifier
            ) != nil
            var active = Set<UUID>()
            for patch in AimFFVNPatchCatalog.all {
                if DevicePatchService.latestReceipt(projectID: patch.id) != nil {
                    active.insert(patch.id)
                }
            }
            await MainActor.run {
                guard let store = self else { return }
                store.isGameInstalled = installed
                store.activePatchIDs = active
            }
        }
    }

    func setEnabled(_ enabled: Bool, patch: AimFFVNPatch) {
        guard busyPatchID == nil else { return }
        busyPatchID = patch.id
        Task.detached(priority: .userInitiated) { [weak self] in
            do {
                if enabled {
                    guard let project = patch.makeProject() else {
                        throw PatchPackageError.invalidProject
                    }
                    try PatchPackageCodec.validate(project)
                    _ = try DevicePatchService.apply(project: project)
                } else if let receipt = DevicePatchService.latestReceipt(projectID: patch.id) {
                    try DevicePatchService.restore(receipt: receipt)
                }
                await self?.finish(
                    patchID: patch.id,
                    messageKey: enabled ? "aim.applied_message" : "aim.restored_message"
                )
            } catch let error as PatchPackageError {
                await self?.finish(patchID: patch.id, error: error)
            } catch {
                await self?.finish(patchID: patch.id, error: PatchPackageError.applyFailed)
            }
        }
    }

    private func finish(
        patchID: UUID,
        error: PatchPackageError? = nil,
        messageKey: String? = nil
    ) {
        busyPatchID = nil
        refresh()
        if let error {
            alert = PatchStoreAlert(
                titleKey: "common.failed",
                messageKey: errorKey(for: error),
                messageArgument: errorArgument(for: error)
            )
        } else if let messageKey {
            alert = PatchStoreAlert(titleKey: "common.done", messageKey: messageKey)
        }
    }

    private func errorKey(for error: PatchPackageError) -> String {
        if case .restoreTargetsChanged = error {
            return "aim.error.target_changed"
        }
        return error.localizationKey
    }

    private func errorArgument(for error: PatchPackageError) -> String? {
        if case .restoreTargetsChanged(let paths) = error {
            return paths.prefix(5).joined(separator: "\n")
        }
        return error.localizationArgument
    }
}
