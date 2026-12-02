import Foundation
import IOKit

/// 一块物理磁盘的健康快照（尽力而为）。
///
/// App Store 沙盒应用拿不到完整 SMART 数据（需要私有 API 或特权），
/// 这里只收集 IORegistry 中公开可见的属性；读不到就诚实留空，
/// 由 UI 显示「不可用」而不是编造数值。
struct DiskHealthSnapshot: Equatable, Sendable {
    let temperatureCelsius: Double?
    let smartCapable: Bool?
    let mediaWearoutPercent: Double?
    let powerOnHours: Int64?

    var hasAnyData: Bool {
        temperatureCelsius != nil
            || smartCapable != nil
            || mediaWearoutPercent != nil
            || powerOnHours != nil
    }
}

enum DiskHealthService {

    // MARK: - Parsing

    /// 纯解析函数：从 IORegistry 属性字典提取健康字段（可单测）。
    ///
    /// 部分桥接芯片把 SMART 字段放在顶层，部分放在 `Device Characteristics`
    /// 里；先合并再取值，顶层优先。
    nonisolated static func parse(properties: [String: Any]) -> DiskHealthSnapshot {
        let characteristics = properties["Device Characteristics"] as? [String: Any] ?? [:]
        let merged = properties.merging(characteristics) { current, _ in current }

        let temperature = number(merged["Temperature"])
        let smartCapable = (merged["SMART Capable"] as? NSNumber)?.boolValue
        let wearout = number(merged["Media Wearout Indicator"])
            ?? number(merged["Percentage Used"])
        let hours = number(merged["Power On Hours"]).map { Int64($0) }

        return DiskHealthSnapshot(
            temperatureCelsius: temperature,
            smartCapable: smartCapable,
            mediaWearoutPercent: wearout,
            powerOnHours: hours
        )
    }

    private nonisolated static func number(_ value: Any?) -> Double? {
        guard let value else { return nil }
        if let number = value as? NSNumber { return number.doubleValue }
        if let value = value as? Double { return value }
        if let value = value as? Int64 { return Double(value) }
        return nil
    }

    // MARK: - IOKit lookup

    /// 按 BSD 名定位对应的 `IOBlockStorageDevice`，返回其健康快照；找不到时 nil。
    nonisolated static func snapshot(for disk: PhysicalDisk) -> DiskHealthSnapshot? {
        guard let bsdName = disk.bsdName else { return nil }

        var iterator: io_iterator_t = 0
        guard let matching = IOServiceMatching("IOBlockStorageDevice"),
              IOServiceGetMatchingServices(kIOMainPortDefault, matching, &iterator) == KERN_SUCCESS
        else { return nil }
        defer { IOObjectRelease(iterator) }

        while true {
            let service = IOIteratorNext(iterator)
            if service == 0 { break }
            defer { IOObjectRelease(service) }

            guard wholeMediaBSDName(in: service, depth: 0) == bsdName else { continue }

            var reference: Unmanaged<CFMutableDictionary>?
            guard IORegistryEntryCreateCFProperties(service, &reference, kCFAllocatorDefault, 0) == KERN_SUCCESS,
                  let dictionary = reference?.takeRetainedValue() as NSDictionary?,
                  let properties = dictionary as? [String: Any]
            else { return nil }
            return parse(properties: properties)
        }
        return nil
    }

    /// 从 `IOBlockStorageDevice` 向下找整盘 `IOMedia`（`Whole == true`）的 BSD 名。
    private nonisolated static func wholeMediaBSDName(in service: io_object_t, depth: Int) -> String? {
        guard depth < 5 else { return nil }

        var iterator: io_iterator_t = 0
        guard IORegistryEntryGetChildIterator(service, kIOServicePlane, &iterator) == KERN_SUCCESS else {
            return nil
        }
        defer { IOObjectRelease(iterator) }

        while true {
            let child = IOIteratorNext(iterator)
            if child == 0 { break }
            defer { IOObjectRelease(child) }

            if IOObjectConformsTo(child, "IOMedia") != 0 {
                var reference: Unmanaged<CFMutableDictionary>?
                guard IORegistryEntryCreateCFProperties(child, &reference, kCFAllocatorDefault, 0) == KERN_SUCCESS,
                      let dictionary = reference?.takeRetainedValue() as NSDictionary?
                else { continue }
                let isWhole = (dictionary["Whole"] as? NSNumber)?.boolValue ?? false
                if isWhole, let bsdName = dictionary["BSD Name"] as? String {
                    return bsdName
                }
            }

            if let found = wholeMediaBSDName(in: child, depth: depth + 1) {
                return found
            }
        }
        return nil
    }
}
