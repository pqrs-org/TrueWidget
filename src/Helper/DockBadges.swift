import AppKit
import ApplicationServices

enum DockBadges {
  private static let bundleIdentifier = "com.apple.dock"

  static func read(requestAccess: Bool, includeBadges: Bool) -> DockBadgeSnapshot {
    guard hasAccess(requestAccess: requestAccess) else {
      return DockBadgeSnapshot(hasAccess: false, badges: [])
    }

    guard includeBadges,
      let dock = NSRunningApplication.runningApplications(withBundleIdentifier: bundleIdentifier)
        .first
    else {
      return DockBadgeSnapshot(hasAccess: true, badges: [])
    }

    let application = AXUIElementCreateApplication(dock.processIdentifier)
    AXUIElementSetMessagingTimeout(application, 0.5)
    var children: CFTypeRef?
    let result = AXUIElementCopyAttributeValue(
      application, kAXChildrenAttribute as CFString, &children)
    if result == .apiDisabled {
      return DockBadgeSnapshot(hasAccess: false, badges: [])
    }

    guard
      result == .success,
      let children = children as? [AXUIElement],
      let list = children.first(where: {
        attribute($0, kAXRoleAttribute) == kAXListRole
      })
    else {
      return DockBadgeSnapshot(hasAccess: true, badges: [])
    }

    let items: [AXUIElement] = attribute(list, kAXChildrenAttribute) ?? []
    let badges: [DockBadge] = items.compactMap { item in
      guard attribute(item, kAXSubroleAttribute) == "AXApplicationDockItem",
        let label: String = attribute(item, "AXStatusLabel"),
        !label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
        let title: String = attribute(item, kAXTitleAttribute),
        !title.isEmpty
      else {
        return nil
      }

      return DockBadge(
        appName: title, label: label, appURL: attribute(item, kAXURLAttribute))
    }
    return DockBadgeSnapshot(hasAccess: true, badges: badges)
  }

  private static func hasAccess(requestAccess: Bool) -> Bool {
    if #available(macOS 27.3, *) {
      let options: [String: Any] = [
        kAXTrustedCheckOptionTargetBundleIdentifier as String: bundleIdentifier,
        "AXTrustedCheckOptionPrompt": requestAccess,
      ]
      return AXIsProcessTrustedWithOptions(options as CFDictionary)
    }

    return requestAccess
      ? AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
      : AXIsProcessTrusted()
  }

  private static func attribute<Value>(_ element: AXUIElement, _ name: String) -> Value? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else {
      return nil
    }
    return value as? Value
  }
}
