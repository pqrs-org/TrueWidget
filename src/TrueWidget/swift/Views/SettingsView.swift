import SwiftUI

enum TabTag: String {
  case main
  case cpuUsage
  case time
  case operatingSystem
  case xcode
  case bundle
  case compact
  case update
  case action
  case dock
  case volumes
}

struct SettingsView: View {
  @Binding var showMenuBarExtra: Bool

  @State private var selection: TabTag = .main

  var body: some View {
    TabView(selection: $selection) {
      SettingsMainView(showMenuBarExtra: $showMenuBarExtra)
        .tabItem {
          Label("Main", systemImage: "gearshape")
        }
        .tag(TabTag.main)

      SettingsCPUUsageView()
        .tabItem {
          Label("CPU", systemImage: "cube")
        }
        .tag(TabTag.cpuUsage)

      SettingsTimeView()
        .tabItem {
          Label("Time", systemImage: "cube")
        }
        .tag(TabTag.time)

      SettingsOperatingSystemView()
        .tabItem {
          Label("System", systemImage: "cube")
        }
        .tag(TabTag.operatingSystem)

      SettingsXcodeView()
        .tabItem {
          Label("Xcode", systemImage: "cube")
        }
        .tag(TabTag.xcode)

      SettingsBundleView()
        .tabItem {
          Label("App", systemImage: "cube")
        }
        .tag(TabTag.bundle)

      SettingsCompactView()
        .tabItem {
          Label("Compact", systemImage: "cube")
        }
        .tag(TabTag.compact)

      SettingsUpdateView()
        .tabItem {
          Label("Update", systemImage: "network")
        }
        .tag(TabTag.update)

      SettingsActionView()
        .tabItem {
          Label("Quit, Restart", systemImage: "xmark.rectangle")
        }
        .tag(TabTag.action)

      SettingsDockBadgesView()
        .tabItem {
          Label("Dock", systemImage: "puzzlepiece.extension")
        }
        .tag(TabTag.dock)

      SettingsAutoVolumeUnmounterView()
        .tabItem {
          Label("Volumes", systemImage: "puzzlepiece.extension")
        }
        .tag(TabTag.volumes)
    }
    .scenePadding()
    .frame(width: 800)
  }
}
