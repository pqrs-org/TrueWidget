import AppKit
import SwiftUI

@MainActor
class WindowPositionManager {
  private let window: NSWindow
  private let userSettings: UserSettings
  var widgetFrame: CGRect?

  init(window: NSWindow, userSettings: UserSettings) {
    self.window = window
    self.userSettings = userSettings
  }

  func updateWindowPosition() {
    guard let screenFrame = availableScreenFrame(),
      let position = WidgetPosition(rawValue: userSettings.widgetPosition)
    else {
      window.setFrameOrigin(.zero)
      return
    }

    let windowSize = window.frame.size
    let widget = widgetFrame ?? CGRect(origin: .zero, size: windowSize)
    // SwiftUI measures from the top of the window, while AppKit measures from the bottom.
    let origin = CGPoint(
      x: position.isLeft
        ? screenFrame.minX + userSettings.widgetOffsetX - widget.minX
        : screenFrame.maxX - userSettings.widgetOffsetX - widget.maxX,
      y: position.isTop
        ? screenFrame.maxY - userSettings.widgetOffsetY - (windowSize.height - widget.minY)
        : screenFrame.minY + userSettings.widgetOffsetY - (windowSize.height - widget.maxY))
    if window.frame.origin != origin {
      window.setFrameOrigin(origin)
    }
  }

  func availableScreenFrame() -> CGRect? {
    if let mainScreen = NSScreen.main {
      var screen = mainScreen
      if let widgetScreen = WidgetScreen(rawValue: userSettings.widgetScreen) {
        for s in NSScreen.screens {
          //
          // +--------------------+--------------------+--------------------+
          // |                    |                    |                    |
          // |                    |                    |                    |
          // |                    |                    |                    |
          // |(-100,100)          |(0,100)             |(100,100)           |
          // +--------------------+--------------------+--------------------+
          // |                    |                    |                    |
          // |                    |        main        |                    |
          // |                    |                    |                    |
          // |(-100,0)            |(0,0)               |(100,0)             |
          // +--------------------+--------------------+--------------------+
          // |                    |                    |                    |
          // |                    |                    |                    |
          // |                    |                    |                    |
          // |(-100,-100)         |(0,-100)            |(100,-100)          |
          // +--------------------+--------------------+--------------------+
          //

          switch widgetScreen {
          case WidgetScreen.primary:
            if s.frame.origin == NSPoint.zero {
              screen = s
            }
          case WidgetScreen.bottomLeft:
            if s.frame.origin.x <= screen.frame.origin.x,
              s.frame.origin.y <= screen.frame.origin.y
            {
              screen = s
            }
          case WidgetScreen.bottomRight:
            if s.frame.origin.x >= screen.frame.origin.x,
              s.frame.origin.y <= screen.frame.origin.y
            {
              screen = s
            }
          case WidgetScreen.topLeft:
            if s.frame.origin.x <= screen.frame.origin.x,
              s.frame.origin.y >= screen.frame.origin.y
            {
              screen = s
            }
          case WidgetScreen.topRight:
            if s.frame.origin.x >= screen.frame.origin.x,
              s.frame.origin.y >= screen.frame.origin.y
            {
              screen = s
            }
          case WidgetScreen.leftTop:
            // Leftmost screen (top)
            if s.frame.origin.x < screen.frame.origin.x {
              screen = s
            } else if s.frame.origin.x == screen.frame.origin.x {
              if s.frame.origin.y > screen.frame.origin.y {
                screen = s
              }
            }
          case WidgetScreen.leftBottom:
            // Leftmost screen (bottom)
            if s.frame.origin.x < screen.frame.origin.x {
              screen = s
            } else if s.frame.origin.x == screen.frame.origin.x {
              if s.frame.origin.y < screen.frame.origin.y {
                screen = s
              }
            }
          case WidgetScreen.rightTop:
            // Rightmost screen (top)
            if s.frame.origin.x > screen.frame.origin.x {
              screen = s
            } else if s.frame.origin.x == screen.frame.origin.x {
              if s.frame.origin.y > screen.frame.origin.y {
                screen = s
              }
            }
          case WidgetScreen.rightBottom:
            // Rightmost screen (bottom)
            if s.frame.origin.x > screen.frame.origin.x {
              screen = s
            } else if s.frame.origin.x == screen.frame.origin.x {
              if s.frame.origin.y < screen.frame.origin.y {
                screen = s
              }
            }
          }
        }
      }

      return userSettings.widgetAllowOverlappingWithDock ? screen.frame : screen.visibleFrame
    }

    return nil
  }
}
