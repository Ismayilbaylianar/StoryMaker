import Foundation
import SwiftUI

class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var errorMessage = ""
    
    // Mock authentication for demo purposes
    // In a real app, this would connect to Firebase or another auth service
    func login(email: String, password: String) {
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            // Simple validation
            if email.isEmpty || password.isEmpty {
                self.errorMessage = "Email and password cannot be empty"
                return
            }
            
            // Mock successful login
            if email.contains("@") && password.count >= 6 {
                self.currentUser = User(
                    id: UUID().uuidString,
                    email: email,
                    username: email.components(separatedBy: "@").first ?? "user"
                )
                self.isAuthenticated = true
                self.errorMessage = ""
            } else {
                self.errorMessage = "Invalid email or password"
            }
        }
    }
    
    func register(email: String, username: String, password: String) {
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            // Simple validation
            if email.isEmpty || username.isEmpty || password.isEmpty {
                self.errorMessage = "All fields are required"
                return
            }
            
            if !email.contains("@") {
                self.errorMessage = "Please enter a valid email"
                return
            }
            
            if password.count < 6 {
                self.errorMessage = "Password must be at least 6 characters"
                return
            }
            
            // Mock successful registration
            self.currentUser = User(
                id: UUID().uuidString,
                email: email,
                username: username
            )
            self.isAuthenticated = true
            self.errorMessage = ""
        }
    }
    
    func signOut() {
        self.isAuthenticated = false
        self.currentUser = nil
    }
}