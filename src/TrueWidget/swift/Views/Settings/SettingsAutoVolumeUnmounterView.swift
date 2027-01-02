import AppKit
import ServiceManagement
import SwiftUI

struct SettingsAutoVolumeUnmounterView: View {
  @EnvironmentObject private var userSettings: UserSettings
  @Environment(\.scenePhase) private var scenePhase

  @ObservedObject private var autoVolumeUnmounter = ExtraFeatures.AutoVolumeUnmounter.shared
  @State private var daemonEnabled = PrivilegedDaemonClient.shared.daemonEnabled()

  private static let statusDateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale.current
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
  }()

  var body: some View {
    GroupBox(label: Text("Automatic volume unmounting")) {
      VStack(alignment: .leading, spacing: 12.0) {
        Toggle(isOn: $userSettings.autoVolumeUnmounterEnabled) {
          Text("Enable automatic volume unmounting")
        }
        .switchToggleStyle()
        .onChange(of: userSettings.autoVolumeUnmounterEnabled) { isEnabled in
          if isEnabled {
            autoVolumeUnmounter.start()
          } else {
            autoVolumeUnmounter.stop()
          }
          refreshPrivilegedDaemonStatus()
        }

        PrivilegedHelperPermissionNotice(
          daemonEnabled: daemonEnabled,
          isFeatureEnabled: userSettings.autoVolumeUnmounterEnabled
        ) {
          if !daemonEnabled {
            daemonEnabled = PrivilegedDaemonClient.shared.registerDaemon()
          }
          SMAppService.openSystemSettingsLoginItems()
        }

        if userSettings.autoVolumeUnmounterEnabled {
          if autoVolumeUnmounter.autoUnmountCandidateVolumes.isEmpty {
            Text("No unmountable volumes found.")
              .font(.caption)
          } else {
            List {
              ForEach(autoVolumeUnmounter.autoUnmountCandidateVolumes) { volume in
                VStack(alignment: .leading, spacing: 2) {
                  Toggle(isOn: targetBinding(for: volume.id)) {
                    Label(
                      volume.name,
                      systemImage:
                        volume.path == ""
                        ? "eject"
                        : volume.isInternal
                          ? "internaldrive"
                          : "externaldrive")
                  }
                  .switchToggleStyle()

                  Label("Volume UUID: \(volume.id)", image: "clear")
                    .textSelection(.enabled)
                    .font(.caption)

                  statusLabel(for: volume.id)
                }
              }
            }
            .frame(height: 300)
          }
        }
      }
      .padding()
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .onAppear {
      refreshPrivilegedDaemonStatus()
    }
    .onChange(of: scenePhase) { phase in
      if phase == .active {
        refreshPrivilegedDaemonStatus()
      }
    }
    .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
      refreshPrivilegedDaemonStatus()
    }
  }

  private func targetBinding(for uuid: String) -> Binding<Bool> {
    Binding(
      get: {
        userSettings.autoVolumeUnmounterTargetVolumeUUIDs.contains(uuid)
      },
      set: { isOn in
        var targets = userSettings.autoVolumeUnmounterTargetVolumeUUIDs
        if isOn {
          if !targets.contains(uuid) {
            targets.append(uuid)
          }
        } else {
          targets.removeAll { $0 == uuid }
        }
        userSettings.autoVolumeUnmounterTargetVolumeUUIDs = targets
      }
    )
  }

  private func statusLabel(for uuid: String) -> some View {
    let status = autoVolumeUnmounter.volumeStatusByUUID[uuid]

    return HStack(alignment: .center, spacing: 4.0) {
      Label("Status:", image: "clear")

      statusImage(status)

      Text(statusText(status))
        .textSelection(.enabled)
    }
    .font(.caption)
    .foregroundStyle(
      (status == nil || status?.kind == .disabled)
        ? .secondary
        : .primary
    )
  }

  private func statusText(_ status: ExtraFeatures.AutoVolumeUnmounter.VolumeStatus?) -> String {
    guard let status else {
      return ""
    }

    if status.kind == .disabled {
      return status.displayText
    } else {
      return status.displayText + " [\(Self.statusDateFormatter.string(from: status.time))]"
    }
  }

  private func statusImage(_ status: ExtraFeatures.AutoVolumeUnmounter.VolumeStatus?) -> some View {
    guard let status else {
      return Image("clear")
    }

    switch status.kind {
    case .disabled:
      return Image(systemName: "stop.circle")

    case .unmounting:
      return Image(systemName: "hourglass")

    case .autoUnmounted:
      return Image(systemName: "checkmark.square")

    case .neverMounted:
      return Image(systemName: "eyes")

    case .unmountError:
      return Image(systemName: "exclamationmark.circle.fill")
    }
  }

  private func refreshPrivilegedDaemonStatus() {
    daemonEnabled = PrivilegedDaemonClient.shared.daemonEnabled()
  }
}

private struct PrivilegedHelperPermissionNotice: View {
  let daemonEnabled: Bool
  let isFeatureEnabled: Bool
  let openSettings: () -> Void

  private var showsWarning: Bool { isFeatureEnabled && !daemonEnabled }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Label(
        """
        Volumes selected here are automatically unmounted once when TrueWidget launches.
        This feature requires the TrueWidget Privileged Helper.
        """,
        systemImage: showsWarning ? WarningBorder.icon : InfoBorder.icon
      )

      if isFeatureEnabled {
        HStack {
          Label(
            daemonEnabled ? "Privileged Helper: Enabled" : "Privileged Helper: Not enabled",
            systemImage: daemonEnabled ? "checkmark.circle" : "xmark.circle"
          )
          .font(.caption)
          .foregroundStyle(daemonEnabled ? Color.green : Color.red)

          Spacer(minLength: 12)

          PermissionSettingsButton(
            isGranted: daemonEnabled,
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
}

struct PrivilegedHelperPermissionNoticePreview: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text("Volumes · All macOS versions").font(.headline)

      PrivilegedHelperPermissionNotice(daemonEnabled: true, isFeatureEnabled: true) {
        SMAppService.openSystemSettingsLoginItems()
      }
      PrivilegedHelperPermissionNotice(daemonEnabled: false, isFeatureEnabled: true) {
        SMAppService.openSystemSettingsLoginItems()
      }
      PrivilegedHelperPermissionNotice(daemonEnabled: false, isFeatureEnabled: false) {
        SMAppService.openSystemSettingsLoginItems()
      }
    }
  }
}

@available(macOS 14.0, *)
#Preview("Privileged Helper access", traits: .sizeThatFitsLayout) {
  PrivilegedHelperPermissionNoticePreview()
    .padding()
    .frame(width: 750)
}
