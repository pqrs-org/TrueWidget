import Foundation

let helperServiceName = "org.pqrs.TrueWidget.Helper"

struct DockBadge: Codable, Equatable {
  let appName: String
  let label: String
  let appURL: URL?
}

struct DockBadgeSnapshot: Codable {
  let hasAccess: Bool
  let badges: [DockBadge]
}

@objc
protocol HelperProtocol {
  //
  // AppleAccount
  //

  func appleAccount(reply: @escaping (String) -> Void)

  //
  // BundleVersions
  //

  func bundleVersions(paths: [String], reply: @escaping ([String: [String: String]]) -> Void)

  func dockBadges(
    requestAccess: Bool, includeBadges: Bool, reply: @escaping @Sendable (Data?) -> Void)

  //
  // TopCommand
  //

  func topCommand(reply: @escaping @Sendable (Double, [[String: String]]) -> Void)
  func stopTopCommand()

  //
  // Diskutil
  //

  func apfsListPlist(reply: @escaping (Data?, String) -> Void)
}
