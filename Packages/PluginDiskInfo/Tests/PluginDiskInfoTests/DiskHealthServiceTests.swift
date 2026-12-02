import Foundation
import Testing
@testable import PluginDiskInfo

@Suite("DiskHealthService.parse")
struct DiskHealthServiceTests {
    @Test("reads temperature from top-level properties")
    func topLevelTemperature() {
        let snapshot = DiskHealthService.parse(properties: ["Temperature": 38.5])
        #expect(snapshot.temperatureCelsius == 38.5)
    }

    @Test("reads temperature from Device Characteristics")
    func nestedTemperature() {
        let snapshot = DiskHealthService.parse(properties: [
            "Device Characteristics": ["Temperature": 41.0],
        ])
        #expect(snapshot.temperatureCelsius == 41.0)
    }

    @Test("top-level properties win over Device Characteristics")
    func topLevelWins() {
        let snapshot = DiskHealthService.parse(properties: [
            "Temperature": 33.0,
            "Device Characteristics": ["Temperature": 44.0],
        ])
        #expect(snapshot.temperatureCelsius == 33.0)
    }

    @Test("falls back to Percentage Used for wearout")
    func wearoutFallback() {
        let snapshot = DiskHealthService.parse(properties: ["Percentage Used": 8])
        #expect(snapshot.mediaWearoutPercent == 8)
    }

    @Test("prefers Media Wearout Indicator over Percentage Used")
    func wearoutPreference() {
        let snapshot = DiskHealthService.parse(properties: [
            "Media Wearout Indicator": 12,
            "Percentage Used": 8,
        ])
        #expect(snapshot.mediaWearoutPercent == 12)
    }

    @Test("reads SMART capability and power-on hours")
    func smartAndHours() {
        let snapshot = DiskHealthService.parse(properties: [
            "SMART Capable": true,
            "Power On Hours": 1_234,
        ])
        #expect(snapshot.smartCapable == true)
        #expect(snapshot.powerOnHours == 1_234)
    }

    @Test("missing keys produce an empty snapshot")
    func emptySnapshot() {
        let snapshot = DiskHealthService.parse(properties: [:])
        #expect(!snapshot.hasAnyData)
        #expect(snapshot.temperatureCelsius == nil)
        #expect(snapshot.smartCapable == nil)
        #expect(snapshot.mediaWearoutPercent == nil)
        #expect(snapshot.powerOnHours == nil)
    }

    @Test("non-numeric values are ignored")
    func malformedValues() {
        let snapshot = DiskHealthService.parse(properties: [
            "Temperature": "hot",
            "Power On Hours": [1, 2, 3],
        ])
        #expect(!snapshot.hasAnyData)
    }
}
