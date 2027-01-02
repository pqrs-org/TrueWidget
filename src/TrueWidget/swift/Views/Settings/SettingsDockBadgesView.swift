import SwiftUI

struct SettingsDockBadgesView: View {
  @Environment(\.openURL) private var openURL
  @EnvironmentObject private var userSettings: UserSettings

  var body: some View {
    GroupBox(label: Text("Dock badges")) {
      VStack(alignment: .leading) {
        Toggle("Show Dock badges", isOn: $userSettings.showDockBadges)
          .switchToggleStyle()

        DockBadgePermissionNotice(
          dockBadgeAccess: userSettings.hasDockBadgeAccess,
          isFeatureEnabled: userSettings.showDockBadges,
          settings: .current
        ) {
          if let settingsURL = AccessibilitySettings.current.settingsURL {
            openURL(settingsURL)
          }
        }

        if userSettings.showDockBadges {
          Toggle("Click a badge to activate its app", isOn: $userSettings.dockBadgesClickToFocus)
            .switchToggleStyle()

          Toggle("Always use red badges", isOn: $userSettings.dockBadgesAlwaysRed)
            .switchToggleStyle()

          Picker("Position relative to widget", selection: $userSettings.dockBadgesPosition) {
            Text("Above (Default)").tag(DockBadgesPosition.above.rawValue)
            Text("Below").tag(DockBadgesPosition.below.rawValue)
            Text("Left").tag(DockBadgesPosition.left.rawValue)
            Text("Right").tag(DockBadgesPosition.right.rawValue)
          }

          HStack(spacing: 20) {
            HStack {
              Text("Width:")

              DoubleTextField(
                value: $userSettings.dockBadgesWidth,
                range: 1...10000,
                step: 10,
                maximumFractionDigits: 1,
                width: 50)

              Text("pt")
            }

            HStack {
              Text("Font size:")

              DoubleTextField(
                value: $userSettings.dockBadgesFontSize,
                range: 1...1000,
                step: 2,
                maximumFractionDigits: 1,
                width: 40)

              Text("pt")
            }

            HStack {
              Text("Icon size:")

              DoubleTextField(
                value: $userSettings.dockBadgesIconSize,
                range: 1...1000,
                step: 2,
                maximumFractionDigits: 1,
                width: 40)

              Text("pt")
            }
          }
        }
      }
      .padding()
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }
}

private enum AccessibilitySettings {
  case accessibility
  case deviceControlAndDataAccess
  case protectionOverride

  static var current: Self {
    if #available(macOS 27.3, *) {
      return .protectionOverride
    }
    if #available(macOS 27, *) {
      return .deviceControlAndDataAccess
    }
    return .accessibility
  }

  var settingsURL: URL? {
    if self == .protectionOverride {
      return URL(
        string:
          "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility"
      )
    }
    return URL(
      string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
  }
}

private struct DockBadgePermissionNotice: View {
  let dockBadgeAccess: Bool?
  let isFeatureEnabled: Bool
  let settings: AccessibilitySettings
  let openSettings: () -> Void

  private var showsWarning: Bool { isFeatureEnabled && dockBadgeAccess == false }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Label(
        permissionNotice,
        systemImage: showsWarning ? WarningBorder.icon : InfoBorder.icon
      )

      if showsWarning {
        Text(permissionInstructions)
          .font(.caption)
      }

      if isFeatureEnabled {
        HStack {
          permissionStatus
            .font(.caption)

          Spacer(minLength: 12)

          PermissionSettingsButton(
            isGranted: dockBadgeAccess == true,
            openSettings: openSettings
          )
        }
      } else {
        Label("No action needed.", systemImage: "checkmark.circle")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    }
    .lineLimit(nil)
    .fixedSize(horizontal: false, vertical: true)
    .if(showsWarning) { $0.modifier(WarningBorder()) }
    .if(!showsWarning) { $0.modifier(InfoBorder()) }
  }

  @ViewBuilder private var permissionStatus: some View {
    switch dockBadgeAccess {
    case true?:
      Label("Dock access: Granted", systemImage: "checkmark.circle")
        .foregroundStyle(.green)
    case false?:
      Label("Dock access: Not granted", systemImage: "xmark.circle")
        .foregroundStyle(.red)
    case nil:
      Label("Dock access: Unknown", systemImage: "questionmark.circle")
    }
  }

  private var permissionNotice: LocalizedStringKey {
    if settings == .protectionOverride {
      return """
        Showing Dock badges requires access to the Dock through System & App Protection Override. \
        Full override grants broad access to your Mac. For Dock badges, TrueWidget reads only the Dock.
        """
    }
    return "Showing Dock badges requires macOS accessibility permission to read the Dock."
  }

  private var permissionInstructions: LocalizedStringKey {
    if settings == .protectionOverride {
      return """
        Open System Settings → Privacy & Security → System & App Protection Override.
        Click +, add TrueWidget, then choose Override System Protections. Review each item and click OK, then click Allow System & App Protection Override and authenticate.
        """
    }
    if settings == .deviceControlAndDataAccess {
      return "Go to System Settings → Privacy & Security → Device Control and Data Access."
    }
    return "Allow access in System Settings → Privacy & Security → Accessibility."
  }
}

struct PermissionSettingsButton: View {
  @State private var isOpeningSettings = false

  let isGranted: Bool
  let openSettings: () -> Void

  var body: some View {
    Button {
      isOpeningSettings = true
    } label: {
      HStack(spacing: 6) {
        if isOpeningSettings {
          ProgressView()
            .controlSize(.small)
            .accessibilityLabel("Opening System Settings")
        }
        Label("Open System Settings...", systemImage: "arrow.forward.circle.fill")
      }
    }
    .if(isGranted) {
      $0.buttonStyle(.borderless)
        .foregroundStyle(.secondary)
        .focusable(false)
    }
    .if(!isGranted) { $0.buttonStyle(.bordered) }
    .disabled(isOpeningSettings)
    .task(id: isOpeningSettings) {
      guard isOpeningSettings, !Task.isCancelled else { return }
      await Task.yield()
      guard !Task.isCancelled else { return }
      openSettings()
      if NSWorkspace.shared.frontmostApplication?.bundleIdentifier != "com.apple.systempreferences"
      {
        try? await Task.sleep(for: .seconds(8))
      }
      guard !Task.isCancelled else { return }
      isOpeningSettings = false
    }
    .onReceive(
      NSWorkspace.shared.notificationCenter.publisher(
        for: NSWorkspace.didActivateApplicationNotification)
    ) { notification in
      let application =
        notification.userInfo?[NSWorkspace.applicationUserInfoKey]
        as? NSRunningApplication
      if isOpeningSettings && application?.bundleIdentifier == "com.apple.systempreferences" {
        isOpeningSettings = false
      }
    }
  }
}

private struct DockBadgePermissionNoticePreview: View {
  @Environment(\.openURL) private var openURL

  let title: LocalizedStringKey
  let settings: AccessibilitySettings

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text(title).font(.headline)

      DockBadgePermissionNotice(
        dockBadgeAccess: true, isFeatureEnabled: true, settings: settings
      ) { openCurrentSettings() }
      DockBadgePermissionNotice(
        dockBadgeAccess: false, isFeatureEnabled: true, settings: settings
      ) { openCurrentSettings() }
      DockBadgePermissionNotice(
        dockBadgeAccess: nil, isFeatureEnabled: true, settings: settings
      ) { openCurrentSettings() }
      DockBadgePermissionNotice(
        dockBadgeAccess: false, isFeatureEnabled: false, settings: settings
      ) { openCurrentSettings() }
    }
  }

  private func openCurrentSettings() {
    if let url = AccessibilitySettings.current.settingsURL {
      openURL(url)
    }
  }
}

@available(macOS 14.0, *)
#Preview("Dock and Volumes permissions", traits: .sizeThatFitsLayout) {
  ScrollView {
    VStack(alignment: .leading, spacing: 24) {
      DockBadgePermissionNoticePreview(
        title: "Dock · macOS 27.3 and later", settings: .protectionOverride)
      DockBadgePermissionNoticePreview(
        title: "Dock · macOS 27.0–27.2", settings: .deviceControlAndDataAccess)
      DockBadgePermissionNoticePreview(title: "Dock · macOS 13–26", settings: .accessibility)
      PrivilegedHelperPermissionNoticePreview()
    }
    .padding()
  }
  .frame(width: 750, height: 560)
}
