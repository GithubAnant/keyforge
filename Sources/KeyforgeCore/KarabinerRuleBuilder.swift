import Foundation

public enum KarabinerRuleBuilder {
    public static let ruleDescriptionPrefix = "Keyforge: RAPOO 9010M external keyboard"

    public static func buildRule(
        device: DeviceIdentifier,
        configuration: RemapConfiguration
    ) -> [String: Any] {
        var manipulators: [[String: Any]] = []

        if configuration.rightControlToRightOption {
            manipulators.append(keyToKey(from: "right_control", to: "right_option", device: device))
        }

        if configuration.leftControlToLeftOption {
            manipulators.append(keyToKey(from: "left_control", to: "left_option", device: device))
        }

        if configuration.rightCommandToRightOption {
            manipulators.append(keyToKey(from: "right_command", to: "right_option", device: device))
        }

        if configuration.rightOptionToRightCommand {
            manipulators.append(keyToKey(from: "right_option", to: "right_command", device: device))
        }

        switch configuration.functionRowMode {
        case .untouched:
            break
        case .standardFunctionKeys:
            manipulators.append(contentsOf: standardFunctionKeyManipulators(device: device))
        case .appleMediaKeys:
            manipulators.append(contentsOf: appleMediaKeyManipulators(device: device))
        }

        if configuration.includeRapooMediaHotkeys {
            manipulators.append(contentsOf: rapooConsumerHotkeyManipulators(device: device))
        }

        if manipulators.isEmpty {
            manipulators.append(noopManipulator(device: device))
        }

        return [
            "description": "\(ruleDescriptionPrefix) (\(device.vendorID):\(device.productID))",
            "manipulators": manipulators
        ]
    }

    private static func keyToKey(from: String, to: String, device: DeviceIdentifier) -> [String: Any] {
        [
            "type": "basic",
            "from": [
                "key_code": from,
                "modifiers": ["optional": ["any"]]
            ],
            "to": [
                ["key_code": to]
            ],
            "conditions": deviceConditions(device)
        ]
    }

    private static func standardFunctionKeyManipulators(device: DeviceIdentifier) -> [[String: Any]] {
        (1...12).map { index in
            [
                "type": "basic",
                "from": [
                    "key_code": "f\(index)",
                    "modifiers": ["optional": ["any"]]
                ],
                "to": [
                    [
                        "key_code": "f\(index)",
                        "modifiers": ["fn"]
                    ]
                ],
                "conditions": deviceConditions(device) + [
                    [
                        "type": "variable_unless",
                        "name": "system.use_fkeys_as_standard_function_keys",
                        "value": true
                    ]
                ]
            ]
        }
    }

    private static func appleMediaKeyManipulators(device: DeviceIdentifier) -> [[String: Any]] {
        let mappings: [(String, String)] = [
            ("f1", "display_brightness_decrement"),
            ("f2", "display_brightness_increment"),
            ("f3", "mission_control"),
            ("f4", "launchpad"),
            ("f5", "illumination_decrement"),
            ("f6", "illumination_increment"),
            ("f7", "rewind"),
            ("f8", "play_or_pause"),
            ("f9", "fastforward"),
            ("f10", "mute"),
            ("f11", "volume_decrement"),
            ("f12", "volume_increment")
        ]

        return mappings.map { from, to in
            [
                "type": "basic",
                "from": [
                    "key_code": from,
                    "modifiers": ["optional": ["any"]]
                ],
                "to": [
                    ["consumer_key_code": to]
                ],
                "conditions": deviceConditions(device)
            ]
        }
    }

    private static func rapooConsumerHotkeyManipulators(device: DeviceIdentifier) -> [[String: Any]] {
        let mappings: [(String, String)] = [
            ("display_brightness_decrement", "f1"),
            ("display_brightness_increment", "f2"),
            ("rewind", "f8"),
            ("play_or_pause", "f6"),
            ("fastforward", "f9"),
            ("mute", "f12"),
            ("volume_decrement", "f10"),
            ("volume_increment", "f11")
        ]

        return mappings.map { from, to in
            [
                "type": "basic",
                "from": [
                    "consumer_key_code": from,
                    "modifiers": ["optional": ["any"]]
                ],
                "to": [
                    [
                        "key_code": to,
                        "modifiers": ["fn"]
                    ]
                ],
                "conditions": deviceConditions(device)
            ]
        }
    }

    private static func noopManipulator(device: DeviceIdentifier) -> [String: Any] {
        [
            "type": "basic",
            "from": [
                "key_code": "vk_none"
            ],
            "to": [
                ["key_code": "vk_none"]
            ],
            "conditions": deviceConditions(device)
        ]
    }

    private static func deviceConditions(_ device: DeviceIdentifier) -> [[String: Any]] {
        [
            [
                "type": "device_if",
                "identifiers": [
                    device.karabinerConditionIdentifier
                ],
                "description": "Only the selected external RAPOO keyboard"
            ]
        ]
    }
}
