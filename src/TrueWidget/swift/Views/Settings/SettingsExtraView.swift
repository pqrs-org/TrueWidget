import SwiftUI

struct SettingsExtraView: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 25.0) {
      SettingsDockBadgesView()
      SettingsAutoVolumeUnmounterView()
    }
  }
}
