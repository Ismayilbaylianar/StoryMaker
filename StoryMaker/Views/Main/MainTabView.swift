import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var storyViewModel = StoryViewModel()
    
    var body: some View {
        TabView {
            CreateStoryView()
                .environmentObject(storyViewModel)
                .tabItem {
                    Label("Create", systemImage: "plus.circle")
                }
            
            LibraryView()
                .environmentObject(storyViewModel)
                .tabItem {
                    Label("Library", systemImage: "books.vertical")
                }
            
            ProfileView()
                .environmentObject(authViewModel)
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
        }
        .onAppear {
            if let userId = authViewModel.currentUser?.id {
                storyViewModel.loadUserStories(userId: userId)
            }
        }
    }
}