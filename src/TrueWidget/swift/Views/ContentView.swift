import SettingsAccess
import SwiftUI

struct ContentView: View {
  @Environment(\.openSettingsLegacy) var openSettingsLegacy
  private var window: NSWindow
  @ObservedObject private var userSettings: UserSettings
  @StateObject private var displayMonitor = DisplayMonitor()

  @State private var widgetHovered = false
  @State private var dockBadgesHovered = false
  @State private var dockBadges: [DockBadge] = []
  @State private var screenSize: CGSize?
  private let windowPositionManager: WindowPositionManager

  init(window: NSWindow, userSettings: UserSettings) {
    self.window = window
    self.userSettings = userSettings
    windowPositionManager = WindowPositionManager(window: window, userSettings: userSettings)
  }

  var body: some View {
    let layoutSpace = "widgetLayout"
    WidgetWithDockBadgesLayout(
      badgesPosition: DockBadgesPosition(rawValue: userSettings.dockBadgesPosition) ?? .above,
      widgetPosition: WidgetPosition(rawValue: userSettings.widgetPosition) ?? .bottomRight,
      screenSize: screenSize,
      widgetOffset: CGPoint(x: userSettings.widgetOffsetX, y: userSettings.widgetOffsetY)
    ) {
      widget
        .opacity(widgetHovered || hideOnBadgeHover ? 0 : widgetOpacity)
        .whenHovered { updateHover($0, for: $widgetHovered) }
        .onGeometryChange(for: CGRect.self) { geometry in
          geometry.frame(in: .named(layoutSpace))
        } action: { frame in
          Task { @MainActor in
            windowPositionManager.widgetFrame = frame
            windowPositionManager.updateWindowPosition()
          }
        }

      if hasVisibleBadges {
        DockBadgesView(
          badges: dockBadges,
          width: userSettings.dockBadgesWidth,
          fontSize: userSettings.dockBadgesFontSize,
          iconSize: userSettings.dockBadgesIconSize,
          alwaysRed: userSettings.dockBadgesAlwaysRed,
          clickToFocus: clickToFocus
        )
        .opacity(badgeOpacity)
        .whenHovered { updateHover($0, for: $dockBadgesHovered) }
        .onDisappear { dockBadgesHovered = false }
      }
    }
    .coordinateSpace(name: layoutSpace)
    .foregroundColor(.white)
    .task(id: userSettings.showDockBadges) {
      guard !Task.isCancelled else { return }
      guard userSettings.showDockBadges else {
        dockBadges = []
        userSettings.hasDockBadgeAccess = nil
        return
      }

      var requestAccess = true
      while !Task.isCancelled {
        let snapshot = await HelperClient.shared.dockBadges(
          requestAccess: requestAccess, includeBadges: showsDockBadges)
        guard !Task.isCancelled else { return }
        requestAccess = false
        if userSettings.hasDockBadgeAccess != snapshot?.hasAccess {
          userSettings.hasDockBadgeAccess = snapshot?.hasAccess
        }
        let updated = showsDockBadges ? snapshot?.badges ?? [] : []
        if dockBadges != updated {
          dockBadges = updated
        }
        try? await Task.sleep(for: .seconds(2))
      }
    }
    .onAppear {
      updateWindowPosition()
    }
    .onChange(of: acceptsBadgeClicks) { acceptsClicks in
      window.ignoresMouseEvents = !acceptsClicks
    }
    .onReceive(
      NotificationCenter.default.publisher(for: windowPositionUpdateNeededNotification)
    ) { _ in
      Task { @MainActor in
        updateWindowPosition()
      }
    }
    .onReceive(NotificationCenter.default.publisher(for: openSettingsNotification)) { _ in
      Task { @MainActor in
        try? openSettingsLegacy()
      }
    }
  }

  private var widgetOpacity: Double {
    userSettings.widgetAppearance == WidgetAppearance.hidden.rawValue
      ? 0 : userSettings.widgetOpacity
  }

  private var hasVisibleBadges: Bool {
    showsDockBadges && !dockBadges.isEmpty
  }

  private var clickToFocus: Bool {
    userSettings.dockBadgesClickToFocus
  }

  private var hideOnBadgeHover: Bool {
    hasVisibleBadges && dockBadgesHovered && !clickToFocus
  }

  private var badgeOpacity: Double {
    !clickToFocus && (widgetHovered || dockBadgesHovered) ? 0 : widgetOpacity
  }

  private var acceptsBadgeClicks: Bool {
    hasVisibleBadges && dockBadgesHovered && clickToFocus && widgetOpacity > 0
      && dockBadges.contains { $0.appURL?.isFileURL == true }
  }

  private func updateHover(_ hovered: Bool, for region: Binding<Bool>) {
    if hovered {
      withAnimation(.easeInOut(duration: userSettings.widgetFadeOutDuration / 1000.0)) {
        region.wrappedValue = true
      }
    } else {
      region.wrappedValue = false
    }
  }

  private func updateWindowPosition() {
    screenSize = windowPositionManager.availableScreenFrame()?.size
    windowPositionManager.updateWindowPosition()
  }

  private var widget: some View {
    VStack {
      if isCompactView() {
        CompactView(userSettings: userSettings)
      } else {
        VStack(alignment: .leading, spacing: 10.0) {
          if MainOperatingSystemView.isVisible(for: userSettings) {
            MainOperatingSystemView(userSettings: userSettings)
          }

          if MainXcodeView.isVisible(for: userSettings) {
            MainXcodeView(userSettings: userSettings)
          }

          if MainBundleView.isVisible(for: userSettings) {
            MainBundleView(userSettings: userSettings)
          }

          if MainCPUUsageView.isVisible(for: userSettings) {
            MainCPUUsageView(userSettings: userSettings)
          }

          if MainTimeView.isVisible(for: userSettings) {
            MainTimeView(userSettings: userSettings)
          }
        }
      }
    }
    .padding()
    .if(!isCompactView()) {
      $0.frame(width: userSettings.widgetWidth)
    }
    .fixedSize()
    .background(.black, in: RoundedRectangle(cornerRadius: 12))
    .overlay(
      RoundedRectangle(cornerRadius: 12)
        .stroke(.black, lineWidth: 4)
    )
    .clipShape(RoundedRectangle(cornerRadius: 12))
  }

  private var showsDockBadges: Bool {
    userSettings.showDockBadges && userSettings.widgetAppearance != WidgetAppearance.hidden.rawValue
  }

  private func isCompactView() -> Bool {
    switch userSettings.widgetAppearance {
    case WidgetAppearance.compact.rawValue:
      return true
    case WidgetAppearance.autoCompact.rawValue:
      if displayMonitor.displayCount <= userSettings.autoCompactDisplayCount {
        return true
      }
      return false
    default:
      return false
    }
  }
}
