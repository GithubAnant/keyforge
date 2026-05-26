import Foundation

public struct DeviceIdentifier: Codable, Hashable, Identifiable {
    public var vendorID: Int
    public var productID: Int
    public var deviceAddress: String?
    public var locationID: Int?
    public var isKeyboard: Bool
    public var isPointingDevice: Bool
    public var isBuiltInKeyboard: Bool
    public var manufacturer: String?
    public var product: String?
    public var transport: String?

    public init(
        vendorID: Int,
        productID: Int,
        deviceAddress: String? = nil,
        locationID: Int? = nil,
        isKeyboard: Bool = true,
        isPointingDevice: Bool = false,
        isBuiltInKeyboard: Bool = false,
        manufacturer: String? = nil,
        product: String? = nil,
        transport: String? = nil
    ) {
        self.vendorID = vendorID
        self.productID = productID
        self.deviceAddress = deviceAddress?.nilIfBlank
        self.locationID = locationID
        self.isKeyboard = isKeyboard
        self.isPointingDevice = isPointingDevice
        self.isBuiltInKeyboard = isBuiltInKeyboard
        self.manufacturer = manufacturer?.nilIfBlank
        self.product = product?.nilIfBlank
        self.transport = transport?.nilIfBlank
    }

    public var id: String {
        [
            String(vendorID),
            String(productID),
            deviceAddress ?? "no-address",
            String(locationID ?? -1),
            String(isKeyboard),
            String(isBuiltInKeyboard)
        ].joined(separator: ":")
    }

    public var displayName: String {
        let parts = [manufacturer, product].compactMap { $0?.nilIfBlank }
        if !parts.isEmpty {
            return parts.joined(separator: " ")
        }

        if let transport {
            return "\(transport) keyboard \(vendorID):\(productID)"
        }

        return "Keyboard \(vendorID):\(productID)"
    }

    public var detailLine: String {
        var parts = ["vendor \(vendorID)", "product \(productID)"]
        if let deviceAddress {
            parts.append("address \(deviceAddress)")
        }
        if let locationID {
            parts.append("location \(locationID)")
        }
        if isBuiltInKeyboard {
            parts.append("built-in")
        }
        return parts.joined(separator: " / ")
    }

    public var isSafeExternalKeyboardTarget: Bool {
        isKeyboard && !isBuiltInKeyboard && vendorID > 0 && productID > 0
    }

    public var karabinerConditionIdentifier: [String: Any] {
        var identifier: [String: Any] = [
            "vendor_id": vendorID,
            "product_id": productID,
            "is_keyboard": true,
            "is_built_in_keyboard": false
        ]

        if let deviceAddress {
            identifier["device_address"] = deviceAddress
        }

        return identifier
    }
}

extension DeviceIdentifier {
    init?(json dictionary: [String: Any]) {
        let identifiers = dictionary["identifiers"] as? [String: Any]
        let source = identifiers ?? dictionary

        guard
            let vendorID = Self.intValue(source["vendor_id"] ?? dictionary["vendor_id"]),
            let productID = Self.intValue(source["product_id"] ?? dictionary["product_id"])
        else {
            return nil
        }

        let isKeyboard = Self.boolValue(source["is_keyboard"] ?? dictionary["is_keyboard"]) ?? false
        let isPointingDevice = Self.boolValue(source["is_pointing_device"] ?? dictionary["is_pointing_device"]) ?? false
        let isBuiltInKeyboard = Self.boolValue(source["is_built_in_keyboard"] ?? dictionary["is_built_in_keyboard"]) ?? false

        guard isKeyboard || isPointingDevice else {
            return nil
        }

        self.init(
            vendorID: vendorID,
            productID: productID,
            deviceAddress: Self.stringValue(source["device_address"] ?? dictionary["device_address"]),
            locationID: Self.intValue(source["location_id"] ?? dictionary["location_id"]),
            isKeyboard: isKeyboard,
            isPointingDevice: isPointingDevice,
            isBuiltInKeyboard: isBuiltInKeyboard,
            manufacturer: Self.stringValue(dictionary["manufacturer"] ?? dictionary["manufacturer_name"]),
            product: Self.stringValue(dictionary["product"] ?? dictionary["product_name"] ?? dictionary["name"]),
            transport: Self.stringValue(dictionary["transport"])
        )
    }

    private static func intValue(_ value: Any?) -> Int? {
        switch value {
        case let int as Int:
            return int
        case let number as NSNumber:
            return number.intValue
        case let string as String:
            return Int(string.trimmingCharacters(in: .whitespacesAndNewlines))
        default:
            return nil
        }
    }

    private static func boolValue(_ value: Any?) -> Bool? {
        switch value {
        case let bool as Bool:
            return bool
        case let number as NSNumber:
            return number.boolValue
        case let string as String:
            switch string.lowercased() {
            case "true", "yes", "1":
                return true
            case "false", "no", "0":
                return false
            default:
                return nil
            }
        default:
            return nil
        }
    }

    private static func stringValue(_ value: Any?) -> String? {
        switch value {
        case let string as String:
            return string.nilIfBlank
        case let number as NSNumber:
            return number.stringValue
        default:
            return nil
        }
    }
}

private extension String {
    var nilIfBlank: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
