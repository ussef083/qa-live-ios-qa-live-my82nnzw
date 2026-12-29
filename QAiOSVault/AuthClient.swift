import Foundation

struct AuthClient {
  let baseURL: String
  let apiKey: String
  func login(email: String, password: String) async throws -> String {
    guard let url = URL(string: baseURL + "/auth/login") else { throw AuthError.invalidCredentials }
    var request = URLRequest(url: url); request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("Bearer " + apiKey, forHTTPHeaderField: "Authorization")
    request.httpBody = try JSONSerialization.data(withJSONObject: ["email": email, "password": password])
    let (data, response) = try await URLSession.shared.data(for: request)
    guard (response as? HTTPURLResponse)?.statusCode == 200, let json = try JSONSerialization.jsonObject(with: data) as? [String: Any], let token = json["token"] as? String else { throw AuthError.invalidCredentials }
    return token
  }
}
