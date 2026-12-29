import SwiftUI

struct LoginView: View {
  @EnvironmentObject var session: SessionStore
  @State private var email = ""
  @State private var password = ""
  @State private var error: String?
  var body: some View {
    NavigationStack {
      Form {
        TextField("Email", text: $email).textContentType(.username).keyboardType(.emailAddress)
        SecureField("Password", text: $password).textContentType(.password)
        if let error { Text(error).foregroundStyle(.red) }
        Button("Sign in") { Task { do { try await session.signIn(email: email, password: password) } catch { self.error = "Unable to sign in" } } }
      }.navigationTitle("QA Vault")
    }
  }
}
