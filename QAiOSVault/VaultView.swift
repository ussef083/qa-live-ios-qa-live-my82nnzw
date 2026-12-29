import SwiftUI

struct VaultView: View {
  @EnvironmentObject var session: SessionStore
  @State private var items = ["Recovery codes", "Work account"]
  @State private var isUnlocked = false
  @State private var isAuthenticating = false
  @State private var unlockError: String?
  private let biometricLock = BiometricLock()

  var body: some View {
    NavigationStack {
      Group {
        if isUnlocked {
          List(items, id: \.self) { item in Text(item) }
        } else {
          lockedView
        }
      }
      .navigationTitle("Vault")
      .toolbar { ToolbarItem { Button("Sign out") { session.signOut() } } }
    }
  }

  private var lockedView: some View {
    VStack(spacing: 16) {
      Image(systemName: "faceid")
        .font(.system(size: 48))
        .foregroundStyle(.blue)
      Text("Vault locked")
        .font(.headline)
      if let unlockError {
        Text(unlockError)
          .font(.footnote)
          .foregroundStyle(.red)
          .multilineTextAlignment(.center)
      }
      Button {
        Task { await unlock() }
      } label: {
        if isAuthenticating {
          ProgressView()
        } else {
          Text("Unlock with Face ID")
        }
      }
      .buttonStyle(.borderedProminent)
      .disabled(isAuthenticating)
      if !biometricLock.isBiometricAvailable() {
        Text("Biometric authentication is not available on this device.")
          .font(.footnote)
          .foregroundStyle(.secondary)
          .multilineTextAlignment(.center)
      }
    }
    .padding()
  }

  @MainActor
  private func unlock() async {
    guard !isAuthenticating else { return }
    isAuthenticating = true
    unlockError = nil
    defer { isAuthenticating = false }

    do {
      let authenticated = try await biometricLock.authenticate(
        reason: "Unlock your vault to view your items"
      )
      if authenticated {
        isUnlocked = true
      }
    } catch {
      unlockError = "Unable to unlock the vault. Please try again."
    }
  }
}
