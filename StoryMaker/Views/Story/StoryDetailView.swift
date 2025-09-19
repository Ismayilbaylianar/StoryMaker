import SwiftUI

struct StoryDetailView: View {
    @EnvironmentObject var storyViewModel: StoryViewModel
    let story: Story
    @State private var isPlaying = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Story header
                VStack(alignment: .leading, spacing: 8) {
                    Text(story.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    HStack {
                        Text(story.topic.rawValue)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(20)
                        
                        Text("\(story.lengthMinutes.description)")
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Color.green.opacity(0.2))
                            .cornerRadius(20)
                        
                        Spacer()
                    }
                }
                .padding(.horizontal)
                
                // Audio controls
                HStack {
                    Button(action: {
                        if isPlaying {
                            storyViewModel.stopSpeech()
                            isPlaying = false
                        } else {
                            storyViewModel.playStory(story)
                            isPlaying = true
                        }
                    }) {
                        HStack {
                            Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .resizable()
                                .frame(width: 24, height: 24)
                            Text(isPlaying ? "Stop" : "Listen")
                        }
                        .padding()
                        .foregroundColor(.white)
                        .background(Color.blue)
                        .cornerRadius(10)
                    }
                    
                    Spacer()
                    
                    if !story.isComplete {
                        Button(action: {
                            // Continue story functionality
                            let _ = storyViewModel.continueStory(story)
                        }) {
                            HStack {
                                Image(systemName: "pencil.circle.fill")
                                    .resizable()
                                    .frame(width: 24, height: 24)
                                Text("Continue")
                            }
                            .padding()
                            .foregroundColor(.white)
                            .background(Color.purple)
                            .cornerRadius(10)
                        }
                        .disabled(storyViewModel.isGenerating)
                    }
                }
                .padding(.horizontal)
                
                // Story content
                Text(story.content)
                    .padding()
                    .lineSpacing(8)
            }
            .padding(.vertical)
        }
        .navigationBarTitle("Story", displayMode: .inline)
        .onDisappear {
            storyViewModel.stopSpeech()
            isPlaying = false
        }
    }
}