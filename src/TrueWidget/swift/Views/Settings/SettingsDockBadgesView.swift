import SwiftUI

struct SettingsDockBadgesView: View {
  @Environment(\.openURL) private var openURL
  @EnvironmentObject private var userSettings: UserSettings

  var body: some View {
    GroupBox(label: Text("Dock badges")) {
      VStack(alignment: .leading) {
        Toggle("Show Dock badges", isOn: $userSettings.showDockBadges)
          .switchToggleStyle()

        VStack(alignment: .leading, spacing: 8) {
          Label(permissionNotice, systemImage: InfoBorder.icon)

          if userSettings.showDockBadges && userSettings.hasDockBadgeAccess == false {
            Text(permissionInstructions)
              .font(.caption)

            Button("Open System Settings...") {
              if let settingsURL = permissionSettingsURL {
                openURL(settingsURL)
              }
            }
          }
        }
        .modifier(InfoBorder())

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

  private var permissionSettingsURL: URL? {
    if #available(macOS 27.3, *) {
      return URL(
        string:
          "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility"
      )
    }
    return URL(
      string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
  }

  private var permissionNotice: LocalizedStringKey {
    if #available(macOS 27.3, *) {
      return """
        Showing Dock badges requires access to the Dock through System & App Protection Override. \
        Full override grants broad access to your Mac. For Dock badges, TrueWidget reads only the Dock. \
        Open the Live Activity in the menu bar to see which apps macOS reports TrueWidget accessing.
        """
    }
    return "Showing Dock badges requires macOS accessibility permission to read the Dock."
  }

  private var permissionInstructions: LocalizedStringKey {
    if #available(macOS 27.3, *) {
      return """
        Open System Settings → Privacy & Security → System & App Protection Override.
        Click +, add TrueWidget, then choose Override System Protections. Review each item and click OK, then click Allow System & App Protection Override and authenticate.
        """
    }
    if #available(macOS 27, *) {
      return "Go to System Settings → Privacy & Security → Device Control and Data Access."
    }
    return "Allow access in System Settings → Privacy & Security → Accessibility."
  }
}
