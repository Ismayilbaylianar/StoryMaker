import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var storyViewModel: StoryViewModel
    @State private var searchText = ""
    
    var filteredStories: [Story] {
        if searchText.isEmpty {
            return storyViewModel.userStories
        } else {
            return storyViewModel.userStories.filter { 
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.topic.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if storyViewModel.userStories.isEmpty {
                    emptyLibraryView
                } else {
                    storyListView
                }
            }
            .navigationTitle("My Stories")
            .searchable(text: $searchText, prompt: "Search stories")
        }
    }
    
    private var emptyLibraryView: some View {
        VStack(spacing: 20) {
            Image(systemName: "books.vertical")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundColor(.gray)
            
            Text("Your library is empty")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("Create your first story to see it here")
                .foregroundColor(.secondary)
            
            NavigationLink(destination: CreateStoryView()) {
                Text("Create a Story")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding(.top)
        }
        .padding()
    }
    
    private var storyListView: some View {
        List {
            ForEach(filteredStories) { story in
                NavigationLink(destination: StoryDetailView(story: story)) {
                    StoryRow(story: story)
                }
            }
            .onDelete { indexSet in
                storyViewModel.deleteStory(at: indexSet)
            }
        }
        .listStyle(InsetGroupedListStyle())
    }
}

struct StoryRow: View {
    let story: Story
    
    var body: some View {
        HStack(spacing: 15) {
            // Topic icon
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: story.topic.imageName)
                    .foregroundColor(.blue)
            }
            
            // Story info
            VStack(alignment: .leading, spacing: 4) {
                Text(story.title)
                    .font(.headline)
                
                Text(story.topic.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Text(story.isComplete ? "Complete" : "In progress")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(story.isComplete ? Color.green.opacity(0.2) : Color.orange.opacity(0.2))
                        .cornerRadius(10)
                    
                    Spacer()
                    
                    Text(formatDate(story.updatedAt))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 5)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}