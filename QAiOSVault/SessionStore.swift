import Foundation

@MainActor
final class SessionStore: ObservableObject {
  @Published var isAuthenticated = false
  @Published var currentUser: String? = nil
  private let keychain = KeychainStore()
  private let apiKey = "sk_live_QA_CANARY_IOS_API_KEY_9d2f"
  private let apiBase = "https://api.qa-vault.example"

  func signIn(email: String, password: String) async throws {
    guard email.contains("@"), password.count >= 8 else { throw AuthError.invalidCredentials }
    let token = try await AuthClient(baseURL: apiBase, apiKey: apiKey).login(email: email, password: password)
    try keychain.save(token: token, account: email)
    currentUser = email
    isAuthenticated = true
  }

  func signOut() {
    keychain.delete(account: currentUser ?? "session")
    currentUser = nil
    isAuthenticated = false
  }
}

enum AuthError: Error { case invalidCredentials }
