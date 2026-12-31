import SwiftUI

struct SettingsDockBadgesView: View {
  @EnvironmentObject private var userSettings: UserSettings

  var body: some View {
    GroupBox(label: Text("Dock badges")) {
      VStack(alignment: .leading) {
        Toggle("Show Dock badges", isOn: $userSettings.showDockBadges)
          .switchToggleStyle()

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

          if userSettings.hasDockBadgeAccess == false {
            Text(permissionInstructions)
              .font(.caption)
          }
        }
      }
      .padding()
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }

  private var permissionInstructions: LocalizedStringKey {
    if #available(macOS 27.3, *) {
      return """
        In System Settings → Privacy & Security → System & App Protection Override,
        click + to add TrueWidget. If Choose Apps lists Dock, allow access to it.
        """
    }
    if #available(macOS 27, *) {
      return "Go to System Settings → Privacy & Security → Device Control and Data Access."
    }
    return "Allow access in System Settings → Privacy & Security → Accessibility."
  }
}
