import AppKit
import Foundation
import KeyforgeCore

@MainActor
final class KeyforgeViewModel: ObservableObject {
    @Published var devices: [DeviceIdentifier] = []
    @Published var selectedDeviceID: DeviceIdentifier.ID?
    @Published var configuration = RemapConfiguration()
    @Published var statusMessage = "Select the RAPOO keyboard, review the generated rule, then apply."
    @Published var karabinerVersion = "Checking..."
    @Published var serviceMessage = ""
    @Published var manualVendorID = ""
    @Published var manualProductID = ""
    @Published var manualDeviceAddress = ""
    @Published var showManualEntry = false

    private let karabiner = KarabinerService()
    private let store = KarabinerConfigStore()

    var selectedDevice: DeviceIdentifier? {
        if let selectedDeviceID,
           let device = devices.first(where: { $0.id == selectedDeviceID }) {
            return device
        }

        return manualDevice
    }

    var manualDevice: DeviceIdentifier? {
        guard
            let vendorID = Int(manualVendorID.trimmingCharacters(in: .whitespacesAndNewlines)),
            let productID = Int(manualProductID.trimmingCharacters(in: .whitespacesAndNewlines))
        else {
            return nil
        }

        return DeviceIdentifier(
            vendorID: vendorID,
            productID: productID,
            deviceAddress: manualDeviceAddress.trimmingCharacters(in: .whitespacesAndNewlines).nilIfBlank,
            isKeyboard: true,
            isPointingDevice: false,
            isBuiltInKeyboard: false,
            manufacturer: "Manual",
            product: "External keyboard"
        )
    }

    var canApply: Bool {
        selectedDevice?.isSafeExternalKeyboardTarget == true
    }

    var previewJSON: String {
        guard let selectedDevice else {
            return "Select a connected external keyboard or enter its identifiers manually."
        }

        let rule = KarabinerRuleBuilder.buildRule(device: selectedDevice, configuration: configuration)
        guard JSONSerialization.isValidJSONObject(rule),
              let data = try? JSONSerialization.data(withJSONObject: rule, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]),
              let string = String(data: data, encoding: .utf8) else {
            return "Unable to render preview."
        }

        return string
    }

    func refresh() {
        if let version = karabiner.version() {
            karabinerVersion = "Karabiner-Elements \(version)"
        } else {
            karabinerVersion = "Karabiner-Elements not found"
        }

        do {
            let keyboards = try karabiner.connectedDevices()
            devices = keyboards
            serviceMessage = keyboards.isEmpty
                ? "No keyboards reported by Karabiner."
                : "\(keyboards.count) keyboard device(s) reported by Karabiner."

            if selectedDeviceID == nil {
                selectedDeviceID = bestDefaultSelection(from: keyboards)?.id
            }
        } catch {
            devices = []
            selectedDeviceID = nil
            serviceMessage = "Karabiner service is not reachable: \(error.localizedDescription)"
        }
    }

    func apply() {
        guard let selectedDevice else {
            statusMessage = "No keyboard selected."
            return
        }

        guard selectedDevice.isSafeExternalKeyboardTarget else {
            statusMessage = "Refusing to apply: the selected device is not a safe external keyboard target."
            return
        }

        do {
            let rule = KarabinerRuleBuilder.buildRule(device: selectedDevice, configuration: configuration)
            let result = try store.install(rule: rule)

            if let backupURL = result.backupURL {
                statusMessage = "Applied to \(result.configURL.path). Backup: \(backupURL.lastPathComponent)."
            } else {
                statusMessage = "Applied to \(result.configURL.path). No previous config existed."
            }
        } catch {
            statusMessage = "Apply failed: \(error.localizedDescription)"
        }
    }

    func removeKeyforgeRules() {
        do {
            let result = try store.removeKeyforgeRules()
            if let backupURL = result.backupURL {
                statusMessage = "Removed Keyforge rules. Backup: \(backupURL.lastPathComponent)."
            } else {
                statusMessage = "Removed Keyforge rules."
            }
        } catch {
            statusMessage = "Remove failed: \(error.localizedDescription)"
        }
    }

    func openKarabiner() {
        let appURL = URL(fileURLWithPath: "/Applications/Karabiner-Elements.app")
        NSWorkspace.shared.open(appURL)
    }

    func openEventViewer() {
        let appURL = URL(fileURLWithPath: "/Applications/Karabiner-EventViewer.app")
        NSWorkspace.shared.open(appURL)
    }

    private func bestDefaultSelection(from devices: [DeviceIdentifier]) -> DeviceIdentifier? {
        devices.first { device in
            device.isSafeExternalKeyboardTarget &&
                device.displayName.localizedCaseInsensitiveContains("rapoo")
        } ?? devices.first(where: \.isSafeExternalKeyboardTarget)
    }
}

private extension String {
    var nilIfBlank: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
