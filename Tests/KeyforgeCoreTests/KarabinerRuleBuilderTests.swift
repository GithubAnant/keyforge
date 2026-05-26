import XCTest
@testable import KeyforgeCore

final class KarabinerRuleBuilderTests: XCTestCase {
    func testRuleContainsExternalDeviceGuardAndModifierMapping() throws {
        let device = DeviceIdentifier(
            vendorID: 1234,
            productID: 5678,
            deviceAddress: "AA-BB-CC-DD",
            isKeyboard: true,
            isBuiltInKeyboard: false,
            manufacturer: "RAPOO",
            product: "BLE KB"
        )

        let rule = KarabinerRuleBuilder.buildRule(device: device, configuration: RemapConfiguration())
        let data = try JSONSerialization.data(withJSONObject: rule, options: [.sortedKeys])
        let json = String(decoding: data, as: UTF8.self)

        XCTAssertTrue(json.contains("\"description\":\"Keyforge: RAPOO 9010M external keyboard (1234:5678)\""))
        XCTAssertTrue(json.contains("\"key_code\":\"right_control\""))
        XCTAssertTrue(json.contains("\"key_code\":\"right_option\""))
        XCTAssertTrue(json.contains("\"vendor_id\":1234"))
        XCTAssertTrue(json.contains("\"product_id\":5678"))
        XCTAssertTrue(json.contains("\"device_address\":\"AA-BB-CC-DD\""))
        XCTAssertTrue(json.contains("\"is_built_in_keyboard\":false"))
    }

    func testConfigInstallReplacesOnlyPreviousKeyforgeRule() throws {
        let existingRule: [String: Any] = [
            "description": "User rule",
            "manipulators": []
        ]
        let oldKeyforgeRule: [String: Any] = [
            "description": "\(KarabinerRuleBuilder.ruleDescriptionPrefix) old",
            "manipulators": []
        ]
        let root: [String: Any] = [
            "profiles": [
                [
                    "name": "Default profile",
                    "selected": true,
                    "complex_modifications": [
                        "rules": [existingRule, oldKeyforgeRule]
                    ]
                ]
            ]
        ]

        let newRule: [String: Any] = [
            "description": "\(KarabinerRuleBuilder.ruleDescriptionPrefix) new",
            "manipulators": [["type": "basic"]]
        ]

        let edited = try KarabinerConfigEditor.installing(rule: newRule, into: root)
        let profiles = try XCTUnwrap(edited["profiles"] as? [[String: Any]])
        let complex = try XCTUnwrap(profiles[0]["complex_modifications"] as? [String: Any])
        let rules = try XCTUnwrap(complex["rules"] as? [[String: Any]])

        XCTAssertEqual(rules.count, 2)
        XCTAssertTrue(rules.contains { ($0["description"] as? String) == "User rule" })
        XCTAssertTrue(rules.contains { ($0["description"] as? String) == "\(KarabinerRuleBuilder.ruleDescriptionPrefix) new" })
    }

    func testConnectedDeviceParserReadsJSONDeviceList() {
        let output = """
        [
          {
            "manufacturer": "RAPOO",
            "product": "RAPOO BLE KB",
            "vendor_id": 9390,
            "product_id": 8195,
            "device_address": "11-22-33-44",
            "is_keyboard": true,
            "is_pointing_device": false,
            "is_built_in_keyboard": false
          }
        ]
        """

        let devices = ConnectedDeviceParser.parse(output)

        XCTAssertEqual(devices.count, 1)
        XCTAssertEqual(devices[0].vendorID, 9390)
        XCTAssertEqual(devices[0].productID, 8195)
        XCTAssertEqual(devices[0].displayName, "RAPOO RAPOO BLE KB")
        XCTAssertTrue(devices[0].isSafeExternalKeyboardTarget)
    }
}
