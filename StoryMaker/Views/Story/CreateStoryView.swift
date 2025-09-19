import SwiftUI

struct CreateStoryView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var storyViewModel: StoryViewModel
    @State private var selectedTopic: StoryTopic = .fantasy
    @State private var selectedLength: StoryLength = .medium
    @State private var navigateToStory = false
    @State private var generatedStory: Story?
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Create a New Story")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)
                
                // Topic selection
                VStack(alignment: .leading) {
                    Text("Choose a Topic")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(StoryTopic.allCases) { topic in
                                TopicCard(topic: topic, isSelected: selectedTopic == topic)
                                    .onTapGesture {
                                        selectedTopic = topic
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
                
                // Length selection
                VStack(alignment: .leading) {
                    Text("Story Length")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ForEach(StoryLength.allCases) { length in
                        LengthOption(length: length, isSelected: selectedLength == length)
                            .onTapGesture {
                                selectedLength = length
                            }
                    }
                }
                .padding()
                
                Spacer()
                
                // Generate button
                Button(action: {
                    if let userId = authViewModel.currentUser?.id {
                        generatedStory = storyViewModel.generateStory(
                            topic: selectedTopic,
                            length: selectedLength,
                            userId: userId
                        )
                        navigateToStory = true
                    }
                }) {
                    Text(storyViewModel.isGenerating ? "Generating..." : "Generate Story")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                        .padding(.horizontal)
                }
                .disabled(storyViewModel.isGenerating)
                
                NavigationLink(
                    destination: generatedStory.map { StoryDetailView(story: $0) } ?? EmptyView(),
                    isActive: $navigateToStory
                ) {
                    EmptyView()
                }
            }
            .navigationBarTitle("Create", displayMode: .inline)
        }
    }
}

struct TopicCard: View {
    let topic: StoryTopic
    let isSelected: Bool
    
    var body: some View {
        VStack {
            Image(systemName: topic.imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .padding()
                .foregroundColor(isSelected ? .white : .blue)
            
            Text(topic.rawValue)
                .font(.caption)
                .fontWeight(isSelected ? .bold : .regular)
                .foregroundColor(isSelected ? .white : .primary)
        }
        .frame(width: 100, height: 120)
        .background(isSelected ? Color.blue : Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct LengthOption: View {
    let length: StoryLength
    let isSelected: Bool
    
    var body: some View {
        HStack {
            Text(length.description)
                .foregroundColor(isSelected ? .blue : .primary)
                .fontWeight(isSelected ? .bold : .regular)
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
    }
}