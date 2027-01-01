import Foundation

/// Hardware device API service — mirrors `services/devices.js`.
struct DevicesService {
    private let client: APIClient

    init(client: APIClient = .shared) {
        self.client = client
    }

    func listDevices() async throws -> [KodaDevice] {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 300_000_000)
            return await MockStore.shared.getAllDevices()
        }

        let response: DeviceListResponse = try await client.request(.listDevices)
        return response.devices
    }

    func getActivePaired() async throws -> KodaDevice? {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 250_000_000)
            return await MockStore.shared.getActivePairedDevice()
        }

        let response: ActivePairedDeviceResponse = try await client.request(.activePairedDevice)
        return response.devices
    }

    func getNearbyDevices() async throws -> [KodaDevice] {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 350_000_000)
            return await MockStore.shared.getNearbyDevices()
        }

        let response: DeviceListResponse = try await client.request(.nearbyDevices)
        return response.devices
    }

    func pairDevice(token: String, label: String) async throws {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 750_000_000)
            await MockStore.shared.pairDevice(token: token, label: label)
            return
        }

        try await client.requestVoid(
            .pairDevice,
            body: PairDevicePayload(deviceToken: token, deviceLabel: label)
        )
    }

    func resetDevice(deviceId: String) async throws {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 450_000_000)
            await MockStore.shared.resetActiveDevice()
            return
        }

        try await client.requestVoid(.resetDevice(id: deviceId))
    }
}
