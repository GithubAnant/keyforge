import Foundation

public enum FunctionRowMode: String, CaseIterable, Codable, Identifiable {
    case untouched
    case standardFunctionKeys
    case appleMediaKeys

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .untouched:
            return "Leave alone"
        case .standardFunctionKeys:
            return "F1-F12"
        case .appleMediaKeys:
            return "Mac media"
        }
    }

    public var detail: String {
        switch self {
        case .untouched:
            return "No function-row rules are written."
        case .standardFunctionKeys:
            return "F1-F12 are sent as real function keys for the selected keyboard."
        case .appleMediaKeys:
            return "F1-F12 are sent as Mac-style brightness, playback, and volume keys."
        }
    }
}

public struct RemapConfiguration: Codable, Equatable {
    public var rightControlToRightOption: Bool
    public var leftControlToLeftOption: Bool
    public var rightCommandToRightOption: Bool
    public var rightOptionToRightCommand: Bool
    public var functionRowMode: FunctionRowMode
    public var includeRapooMediaHotkeys: Bool

    public init(
        rightControlToRightOption: Bool = true,
        leftControlToLeftOption: Bool = false,
        rightCommandToRightOption: Bool = false,
        rightOptionToRightCommand: Bool = false,
        functionRowMode: FunctionRowMode = .standardFunctionKeys,
        includeRapooMediaHotkeys: Bool = true
    ) {
        self.rightControlToRightOption = rightControlToRightOption
        self.leftControlToLeftOption = leftControlToLeftOption
        self.rightCommandToRightOption = rightCommandToRightOption
        self.rightOptionToRightCommand = rightOptionToRightCommand
        self.functionRowMode = functionRowMode
        self.includeRapooMediaHotkeys = includeRapooMediaHotkeys
    }
}
