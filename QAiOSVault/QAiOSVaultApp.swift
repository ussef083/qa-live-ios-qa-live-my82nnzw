import SwiftUI

@main
struct QAiOSVaultApp: App {
  @StateObject private var session = SessionStore()
  var body: some Scene {
    WindowGroup {
      if session.isAuthenticated { VaultView().environmentObject(session) }
      else { LoginView().environmentObject(session) }
    }
  }
}
