import Foundation
import LocalAuthentication

enum BiometricLockError: LocalizedError {
  case unavailable
  case authenticationFailed

  var errorDescription: String? {
    switch self {
    case .unavailable:
      return "Biometric authentication is not available on this device."
    case .authenticationFailed:
      return "Biometric authentication failed."
    }
  }
}

final class BiometricLock {
  /// Returns whether the device supports and has enrolled biometrics (Face ID / Touch ID).
  func isBiometricAvailable() -> Bool {
    let context = LAContext()
    var error: NSError?
    return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
  }

  /// Prompts for biometric authentication and suspends until the user responds.
  @discardableResult
  func authenticate(reason: String = "Unlock your vault") async throws -> Bool {
    let context = LAContext()
    var availabilityError: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &availabilityError) else {
      throw BiometricLockError.unavailable
    }

    return try await withCheckedThrowingContinuation { continuation in
      context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, error in
        if success {
          continuation.resume(returning: true)
        } else if let error {
          continuation.resume(throwing: error)
        } else {
          continuation.resume(throwing: BiometricLockError.authenticationFailed)
        }
      }
    }
  }
}
