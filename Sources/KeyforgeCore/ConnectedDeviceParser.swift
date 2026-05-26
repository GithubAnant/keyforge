import Foundation

public enum ConnectedDeviceParser {
    public static func parse(_ output: String) -> [DeviceIdentifier] {
        let trimmed = output.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return []
        }

        if let data = trimmed.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data),
           let devices = parseJSON(json),
           !devices.isEmpty {
            return devices
        }

        return parsePlainText(trimmed)
    }

    private static func parseJSON(_ value: Any) -> [DeviceIdentifier]? {
        var devices: [DeviceIdentifier] = []
        collectDevices(from: value, into: &devices)
        return devices.isEmpty ? nil : unique(devices)
    }

    private static func collectDevices(from value: Any, into devices: inout [DeviceIdentifier]) {
        if let array = value as? [Any] {
            array.forEach { collectDevices(from: $0, into: &devices) }
            return
        }

        guard let dictionary = value as? [String: Any] else {
            return
        }

        if let device = DeviceIdentifier(json: dictionary) {
            devices.append(device)
        }

        dictionary.values.forEach { collectDevices(from: $0, into: &devices) }
    }

    private static func parsePlainText(_ text: String) -> [DeviceIdentifier] {
        var devices: [DeviceIdentifier] = []
        var currentName: String?
        var fields: [String: String] = [:]

        func flush() {
            guard !fields.isEmpty else {
                return
            }

            if let vendorID = intField("vendor_id", in: fields),
               let productID = intField("product_id", in: fields) {
                devices.append(
                    DeviceIdentifier(
                        vendorID: vendorID,
                        productID: productID,
                        deviceAddress: fields["device_address"],
                        locationID: intField("location_id", in: fields),
                        isKeyboard: boolField("is_keyboard", in: fields) ?? true,
                        isPointingDevice: boolField("is_pointing_device", in: fields) ?? false,
                        isBuiltInKeyboard: boolField("is_built_in_keyboard", in: fields) ?? false,
                        product: currentName
                    )
                )
            }

            currentName = nil
            fields.removeAll()
        }

        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !line.isEmpty else {
                flush()
                continue
            }

            let parts = line.split(separator: ":", maxSplits: 1).map(String.init)
            if parts.count == 2 {
                fields[parts[0].trimmingCharacters(in: .whitespacesAndNewlines)] =
                    parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
            } else if fields.isEmpty {
                currentName = line
            }
        }

        flush()
        return unique(devices)
    }

    private static func intField(_ name: String, in fields: [String: String]) -> Int? {
        fields[name].flatMap { Int($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
    }

    private static func boolField(_ name: String, in fields: [String: String]) -> Bool? {
        guard let value = fields[name]?.lowercased() else {
            return nil
        }
        if ["true", "yes", "1"].contains(value) {
            return true
        }
        if ["false", "no", "0"].contains(value) {
            return false
        }
        return nil
    }

    private static func unique(_ devices: [DeviceIdentifier]) -> [DeviceIdentifier] {
        var seen = Set<String>()
        return devices.filter { device in
            guard !seen.contains(device.id) else {
                return false
            }
            seen.insert(device.id)
            return true
        }
    }
}
