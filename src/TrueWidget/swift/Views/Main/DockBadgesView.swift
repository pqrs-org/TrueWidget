import AppKit
import SwiftUI

struct DockBadgesView: View {
  let badges: [DockBadge]
  let width: CGFloat
  let fontSize: CGFloat
  let iconSize: CGFloat
  let alwaysRed: Bool
  let clickToFocus: Bool

  var body: some View {
    VStack(spacing: 4) {
      ForEach(badges.indices, id: \.self) { index in
        let badge = badges[index]
        if clickToFocus, let url = badge.appURL, url.isFileURL {
          Button {
            let configuration = NSWorkspace.OpenConfiguration()
            NSWorkspace.shared.openApplication(at: url, configuration: configuration)
          } label: {
            badgeRow(badge)
              .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
        } else {
          badgeRow(badge)
        }
      }
    }
    .font(.system(size: fontSize))
    .padding(8)
    .frame(width: width)
    .background(.black)
    .clipShape(RoundedRectangle(cornerRadius: 12))
  }

  private func badgeRow(_ badge: DockBadge) -> some View {
    let badgeDiameter = fontSize * 1.4
    return HStack(spacing: 8) {
      HStack(spacing: 8) {
        if let url = badge.appURL, url.isFileURL {
          Image(nsImage: NSWorkspace.shared.icon(forFile: url.path))
            .resizable()
            .scaledToFit()
            .frame(width: iconSize, height: iconSize)
            .accessibilityHidden(true)
        }

        Text(verbatim: badge.appName)
          .lineLimit(1)
          .truncationMode(.tail)
      }
      .frame(maxWidth: .infinity, alignment: .leading)

      Text(verbatim: badge.label)
        .font(.system(size: fontSize * 0.85, weight: .semibold).monospacedDigit())
        .lineLimit(1)
        .padding(.horizontal, fontSize * 0.35)
        .frame(minWidth: badgeDiameter, minHeight: badgeDiameter)
        .background(badgeColor(for: badge.label), in: Capsule())
        .layoutPriority(1)
    }
  }

  private func badgeColor(for label: String) -> Color {
    if alwaysRed || label.unicodeScalars.contains(where: CharacterSet.decimalDigits.contains) {
      return Color(red: 0.78, green: 0.12, blue: 0.18)
    }
    return .white.opacity(0.22)
  }
}

struct WidgetWithDockBadgesLayout: Layout {
  let badgesPosition: DockBadgesPosition
  let widgetPosition: WidgetPosition
  let screenSize: CGSize?
  let widgetOffset: CGPoint

  private let spacing: CGFloat = 6

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let frames = frames(for: subviews)
    return frames.widget.union(frames.badges).size
  }

  func placeSubviews(
    in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
  ) {
    let frames = frames(for: subviews)

    subviews.first?.place(
      at: frames.widget.offsetBy(dx: bounds.minX, dy: bounds.minY).origin,
      anchor: .topLeading,
      proposal: ProposedViewSize(frames.widget.size))
    subviews.dropFirst().first?.place(
      at: frames.badges.offsetBy(dx: bounds.minX, dy: bounds.minY).origin,
      anchor: .topLeading,
      proposal: ProposedViewSize(frames.badges.size))
  }

  private func frames(for subviews: Subviews) -> (widget: CGRect, badges: CGRect) {
    // Measure the widget by itself so the badge list cannot change its layout.
    let widgetSize = subviews.first?.sizeThatFits(.unspecified) ?? .zero
    let widget = CGRect(origin: .zero, size: widgetSize)
    guard let badges = subviews.dropFirst().first else { return (widget, .null) }
    let badgeSize = badges.sizeThatFits(.unspecified)

    let x = widgetPosition.isLeft ? 0 : widgetSize.width - badgeSize.width
    let y = widgetPosition.isTop ? 0 : widgetSize.height - badgeSize.height
    let origin: CGPoint
    switch positionThatFits(widget: widgetSize, badges: badgeSize) {
    case .above:
      origin = CGPoint(x: x, y: -badgeSize.height - spacing)
    case .below:
      origin = CGPoint(x: x, y: widgetSize.height + spacing)
    case .left:
      origin = CGPoint(x: -badgeSize.width - spacing, y: y)
    case .right:
      origin = CGPoint(x: widgetSize.width + spacing, y: y)
    }

    let badgeFrame = CGRect(origin: origin, size: badgeSize)
    let combined = widget.union(badgeFrame)
    return (
      widget.offsetBy(dx: -combined.minX, dy: -combined.minY),
      badgeFrame.offsetBy(dx: -combined.minX, dy: -combined.minY)
    )
  }

  private func positionThatFits(widget: CGSize, badges: CGSize) -> DockBadgesPosition {
    guard let screenSize else { return badgesPosition }
    let horizontalRoom = screenSize.width - widget.width
    let verticalRoom = screenSize.height - widget.height
    let left = widgetPosition.isLeft ? widgetOffset.x : horizontalRoom - widgetOffset.x
    let top = widgetPosition.isTop ? widgetOffset.y : verticalRoom - widgetOffset.y
    let right = horizontalRoom - left
    let bottom = verticalRoom - top
    let requiredWidth = badges.width + spacing
    let requiredHeight = badges.height + spacing

    // Keep the widget anchored and use the opposite side when only it has room.
    switch badgesPosition {
    case .above: return top < requiredHeight && bottom >= requiredHeight ? .below : .above
    case .below: return bottom < requiredHeight && top >= requiredHeight ? .above : .below
    case .left: return left < requiredWidth && right >= requiredWidth ? .right : .left
    case .right: return right < requiredWidth && left >= requiredWidth ? .left : .right
    }
  }
}
