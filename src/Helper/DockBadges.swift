import AppKit
import ApplicationServices

enum DockBadges {
  static func read(requestAccess: Bool) -> [DockBadge] {
    let trusted =
      requestAccess
      ? AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
      : AXIsProcessTrusted()
    guard trusted,
      let dock = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock")
        .first
    else {
      return []
    }

    let application = AXUIElementCreateApplication(dock.processIdentifier)
    AXUIElementSetMessagingTimeout(application, 0.5)
    let children: [AXUIElement] = attribute(application, kAXChildrenAttribute) ?? []
    guard
      let list = children.first(where: {
        attribute($0, kAXRoleAttribute) == kAXListRole
      })
    else {
      return []
    }

    let items: [AXUIElement] = attribute(list, kAXChildrenAttribute) ?? []
    return items.compactMap { item in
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
  }

  private static func attribute<Value>(_ element: AXUIElement, _ name: String) -> Value? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else {
      return nil
    }
    return value as? Value
  }
}
