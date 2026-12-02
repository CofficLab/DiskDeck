import Foundation
import Testing

@testable import PluginDiskInfo

@MainActor
@Suite("DiskSpeedTestViewModel 目标加载与选择")
struct DiskSpeedTestViewModelTests {
    @Test("空卷清单时仍有临时文件夹目标且自动选中")
    func emptyVolumesFallsBackToTemporaryTarget() {
        let viewModel = DiskSpeedTestViewModel()
        viewModel.syncTargets(from: [])

        #expect(viewModel.targets.count == 1)
        #expect(viewModel.targets.first?.id == "system-temp")
        #expect(viewModel.selectedTargetID == "system-temp")
        #expect(viewModel.selectedTarget != nil)
    }

    @Test("refreshTargets 扫描真实卷后目标非空且已选中")
    func refreshTargetsPopulatesSelection() {
        let viewModel = DiskSpeedTestViewModel()
        viewModel.refreshTargets()

        #expect(!viewModel.targets.isEmpty)
        #expect(viewModel.selectedTarget != nil)
        #expect(viewModel.selectedTargetID == viewModel.targets.first?.id)
    }

    @Test("重新同步时保留现有选择")
    func syncPreservesSelection() {
        let viewModel = DiskSpeedTestViewModel()
        let volumes = [
            volume(id: "vol-root", name: "Macintosh HD", mountPath: "/", isRoot: true),
            volume(id: "vol-b", name: "Beta", mountPath: "/Volumes/Beta"),
        ]
        viewModel.syncTargets(from: volumes)
        viewModel.selectedTargetID = "vol-b"

        viewModel.syncTargets(from: volumes)

        #expect(viewModel.selectedTargetID == "vol-b")
    }

    @Test("选择失效时回退到第一个目标")
    func syncFallsBackWhenSelectionDisappears() {
        let viewModel = DiskSpeedTestViewModel()
        viewModel.syncTargets(from: [
            volume(id: "vol-root", name: "Macintosh HD", mountPath: "/", isRoot: true),
            volume(id: "vol-b", name: "Beta", mountPath: "/Volumes/Beta"),
        ])
        viewModel.selectedTargetID = "vol-b"

        viewModel.syncTargets(from: [
            volume(id: "vol-root", name: "Macintosh HD", mountPath: "/", isRoot: true),
        ])

        #expect(viewModel.targets.map(\.id) == ["system-temp"])
        #expect(viewModel.selectedTargetID == "system-temp")
    }

    @Test("无目标时 start 不启动")
    func startWithoutTargetsDoesNothing() {
        let viewModel = DiskSpeedTestViewModel()
        viewModel.start()

        #expect(!viewModel.isRunning)
        #expect(viewModel.phase == DiskSpeedTestViewModel.Phase.idle)
    }

    private func volume(
        id: String,
        name: String,
        mountPath: String,
        isRoot: Bool = false
    ) -> VolumeSnapshot {
        VolumeSnapshot(
            id: id,
            name: name,
            mountPath: mountPath,
            device: "/dev/disk0s1",
            fileSystem: "apfs",
            total: 1_000_000_000,
            available: 500_000_000,
            availableForImportantUsage: nil,
            isInternal: true,
            isEjectable: false,
            isRemovable: false,
            isReadOnly: false,
            isLocal: true,
            isRoot: isRoot,
            uuid: nil,
            creationDate: nil
        )
    }
}
