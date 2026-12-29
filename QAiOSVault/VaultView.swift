import SwiftUI

struct VaultView: View {
  @EnvironmentObject var session: SessionStore
  @State private var items = ["Recovery codes", "Work account"]
  var body: some View {
    NavigationStack {
      List(items, id: \.self) { item in Text(item) }
      .navigationTitle("Vault")
      .toolbar { ToolbarItem { Button("Sign out") { session.signOut() } } }
    }
  }
}
