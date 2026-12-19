import Foundation

@MainActor
public class HelperClient {
  static let shared = HelperClient()

  private var helperConnection: NSXPCConnection?
  private var helperProxy: HelperProtocol?

  var proxy: HelperProtocol? {
    connectIfNeeded()

    if helperProxy == nil {
      helperProxy = helperConnection?.remoteObjectProxy as? HelperProtocol
    }

    return helperProxy
  }

  func dockBadges(requestAccess: Bool = false) async -> [DockBadge] {
    connectIfNeeded()

    let data: Data? = await withCheckedContinuation { continuation in
      let proxy =
        helperConnection?.remoteObjectProxyWithErrorHandler { @Sendable _ in
          continuation.resume(returning: nil)
        } as? HelperProtocol
      guard let proxy else {
        continuation.resume(returning: nil)
        return
      }
      proxy.dockBadges(requestAccess: requestAccess) { data in
        continuation.resume(returning: data)
      }
    }

    guard let data else { return [] }
    return (try? JSONDecoder().decode([DockBadge].self, from: data)) ?? []
  }

  private func connectIfNeeded() {
    if helperConnection == nil {
      helperConnection = NSXPCConnection(serviceName: helperServiceName)
      helperConnection?.remoteObjectInterface = NSXPCInterface(with: HelperProtocol.self)
      helperConnection?.resume()
    }
  }
}
