import Foundation

public enum KarabinerConfigEditorError: LocalizedError {
    case invalidRoot
    case noProfile

    public var errorDescription: String? {
        switch self {
        case .invalidRoot:
            return "karabiner.json is not a JSON object."
        case .noProfile:
            return "No Karabiner profile could be found or created."
        }
    }
}

public enum KarabinerConfigEditor {
    public static func defaultConfig() -> [String: Any] {
        [
            "global": [
                "check_for_updates_on_startup": true,
                "show_in_menu_bar": true,
                "show_profile_name_in_menu_bar": false
            ],
            "profiles": [
                defaultProfile()
            ]
        ]
    }

    public static func installing(rule: [String: Any], into root: [String: Any]) throws -> [String: Any] {
        try mutate(root) { rules in
            rules.removeAll { rule in
                (rule["description"] as? String)?.hasPrefix(KarabinerRuleBuilder.ruleDescriptionPrefix) == true
            }
            rules.append(rule)
        }
    }

    public static func removingKeyforgeRules(from root: [String: Any]) throws -> [String: Any] {
        try mutate(root) { rules in
            rules.removeAll { rule in
                (rule["description"] as? String)?.hasPrefix(KarabinerRuleBuilder.ruleDescriptionPrefix) == true
            }
        }
    }

    public static func keyforgeRuleCount(in root: [String: Any]) -> Int {
        guard
            let profiles = root["profiles"] as? [[String: Any]],
            let profile = selectedProfile(in: profiles),
            let complex = profile["complex_modifications"] as? [String: Any],
            let rules = complex["rules"] as? [[String: Any]]
        else {
            return 0
        }

        return rules.filter {
            ($0["description"] as? String)?.hasPrefix(KarabinerRuleBuilder.ruleDescriptionPrefix) == true
        }.count
    }

    private static func mutate(
        _ root: [String: Any],
        rulesMutation: (inout [[String: Any]]) -> Void
    ) throws -> [String: Any] {
        var root = root
        var profiles = root["profiles"] as? [[String: Any]] ?? []
        if profiles.isEmpty {
            profiles.append(defaultProfile())
        }

        guard let profileIndex = selectedProfileIndex(in: profiles) else {
            throw KarabinerConfigEditorError.noProfile
        }

        var profile = profiles[profileIndex]
        var complex = profile["complex_modifications"] as? [String: Any] ?? [:]
        var rules = complex["rules"] as? [[String: Any]] ?? []

        rulesMutation(&rules)

        complex["rules"] = rules
        if complex["parameters"] == nil {
            complex["parameters"] = [:]
        }
        profile["complex_modifications"] = complex

        if profile["simple_modifications"] == nil {
            profile["simple_modifications"] = []
        }
        if profile["fn_function_keys"] == nil {
            profile["fn_function_keys"] = []
        }
        if profile["devices"] == nil {
            profile["devices"] = []
        }

        profiles[profileIndex] = profile
        root["profiles"] = profiles

        return root
    }

    private static func selectedProfile(in profiles: [[String: Any]]) -> [String: Any]? {
        if let selected = profiles.first(where: { ($0["selected"] as? Bool) == true }) {
            return selected
        }
        return profiles.first
    }

    private static func selectedProfileIndex(in profiles: [[String: Any]]) -> Int? {
        if let selected = profiles.firstIndex(where: { ($0["selected"] as? Bool) == true }) {
            return selected
        }
        return profiles.indices.first
    }

    private static func defaultProfile() -> [String: Any] {
        [
            "name": "Default profile",
            "selected": true,
            "simple_modifications": [],
            "fn_function_keys": [],
            "complex_modifications": [
                "parameters": [:],
                "rules": []
            ],
            "devices": [],
            "virtual_hid_keyboard": [
                "keyboard_type": "ansi"
            ]
        ]
    }
}
