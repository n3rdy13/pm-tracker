import SwiftUI
import UIKit

extension Color {
    init(light: UInt32, dark: UInt32) {
        func ui(_ v: UInt32) -> UIColor {
            UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        }
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }
}

extension PMStatus {
    var color: Color {
        switch self {
        case .overdue: return Color(light: 0xB3261E, dark: 0xFF8A80)
        case .never: return Color(light: 0x4F46B8, dark: 0xA9A2FF)
        case .soon: return Color(light: 0xA86400, dark: 0xFFC266)
        case .current: return Color(light: 0x2A7A48, dark: 0x7FD69C)
        }
    }
}
