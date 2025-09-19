import SwiftUI

struct AuthView: View {
    @State private var isShowingLogin = true
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationView {
            VStack {
                // App logo and title
                Image(systemName: "book.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.blue)
                    .padding(.top, 50)
                
                Text("StoryMaker")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.bottom, 50)
                
                // Login or Register form
                if isShowingLogin {
                    LoginView()
                } else {
                    RegisterView()
                }
                
                // Toggle between login and register
                Button(action: {
                    withAnimation {
                        isShowingLogin.toggle()
                    }
                }) {
                    Text(isShowingLogin ? "New user? Create an account" : "Already have an account? Log in")
                        .foregroundColor(.blue)
                        .padding()
                }
                
                Spacer()
            }
            .padding()
            .navigationBarHidden(true)
        }
    }
}

struct AuthView_Previews: PreviewProvider {
    static var previews: some View {
        AuthView()
            .environmentObject(AuthViewModel())
    }
}