import Foundation

/// 硬件页视图模型：物理磁盘规格与尽力而为的健康快照。
///
/// 硬件清单很少变化，不做定时轮询；进入页面与手动刷新时读取一次。
@MainActor
final class DiskHardwareViewModel: ObservableObject {
    @Published private(set) var physicalDisks: [PhysicalDisk] = []
    @Published private(set) var healthByDiskID: [String: DiskHealthSnapshot] = [:]
    @Published private(set) var hasLoaded = false

    func reload() {
        physicalDisks = DiskInfoService.loadPhysicalDisks()

        var health: [String: DiskHealthSnapshot] = [:]
        for disk in physicalDisks {
            if let snapshot = DiskHealthService.snapshot(for: disk) {
                health[disk.id] = snapshot
            }
        }
        healthByDiskID = health
        hasLoaded = true
    }

    func health(for disk: PhysicalDisk) -> DiskHealthSnapshot? {
        healthByDiskID[disk.id]
    }
}
