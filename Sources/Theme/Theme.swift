import SwiftUI

enum Theme {
    static let bg       = Color(red: 0.06, green: 0.06, blue: 0.07)
    static let surface  = Color(red: 0.11, green: 0.11, blue: 0.13)
    static let surface2 = Color(red: 0.16, green: 0.16, blue: 0.19)
    static let accent   = Color(red: 0.95, green: 0.26, blue: 0.28)
    static let text     = Color.white
    static let textDim  = Color(white: 0.65)
    static let gold     = Color(red: 0.98, green: 0.78, blue: 0.20)
}

extension View {
    func kkCard() -> some View {
        self.background(Theme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
