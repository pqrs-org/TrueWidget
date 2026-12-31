import SwiftUI

struct InfoBorder: ViewModifier {
  static let icon = "lightbulb"

  let padding: CGFloat?

  init(padding: CGFloat? = nil) {
    self.padding = padding
  }

  func body(content: Content) -> some View {
    content
      .lineLimit(nil)
      .fixedSize(horizontal: false, vertical: true)
      .padding(.all, padding)
      .overlay(
        RoundedRectangle(cornerRadius: 8)
          .stroke(Color.infoForeground, lineWidth: 4)
          .allowsHitTesting(false)
      )
      .overlay(
        RoundedRectangle(cornerRadius: 8)
          .stroke(Color.infoBackground, lineWidth: 2)
          .allowsHitTesting(false)
      )
      .padding(2)
  }
}
