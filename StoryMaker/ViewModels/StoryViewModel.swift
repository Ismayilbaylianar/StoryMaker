import Foundation
import SwiftUI
import AVFoundation

class StoryViewModel: ObservableObject {
    @Published var userStories: [Story] = []
    @Published var isGenerating = false
    @Published var isPlaying = false
    @Published var errorMessage = ""
    
    private var speechSynthesizer = AVSpeechSynthesizer()
    
    // Mock AI story generation
    func generateStory(topic: StoryTopic, length: StoryLength, userId: String) -> Story {
        isGenerating = true
        
        // In a real app, this would call an AI API like OpenAI
        let storyTitle = generateStoryTitle(topic: topic)
        let storyContent = generateStoryContent(topic: topic, length: length)
        
        let newStory = Story(
            userId: userId,
            title: storyTitle,
            content: storyContent,
            topic: topic,
            lengthMinutes: length
        )
        
        // Add to user's stories
        userStories.append(newStory)
        isGenerating = false
        
        return newStory
    }
    
    // Continue an existing story
    func continueStory(_ story: Story) -> Story {
        isGenerating = true
        
        // In a real app, this would call an AI API with the existing story content
        var updatedStory = story
        let continuation = generateStoryContinuation(story: story)
        updatedStory.content += "\n\n" + continuation
        updatedStory.updatedAt = Date()
        
        // Update in the user's stories
        if let index = userStories.firstIndex(where: { $0.id == story.id }) {
            userStories[index] = updatedStory
        }
        
        isGenerating = false
        return updatedStory
    }
    
    // Play story using text-to-speech with storyteller voice
    func playStory(_ story: Story) {
        stopSpeech()
        
        let utterance = AVSpeechUtterance(string: story.content)
        
        // Find a deep male voice if available
        let voices = AVSpeechSynthesisVoice.speechVoices()
        let preferredVoice = voices.first { voice in
            // Look for enhanced quality male voices
            voice.quality == .enhanced && 
            (voice.name.contains("Male") || voice.identifier.contains("male"))
        } ?? AVSpeechSynthesisVoice(language: "en-US")
        
        utterance.voice = preferredVoice
        
        // Storyteller voice characteristics
        utterance.rate = 0.85 * AVSpeechUtteranceDefaultSpeechRate // Slightly slower pace
        utterance.pitchMultiplier = 0.9 // Deeper pitch for warmth
        utterance.volume = 0.8 // Medium volume
        
        // Add pauses at punctuation
        utterance.prefersAssistiveTechnologySettings = false
        
        isPlaying = true
        speechSynthesizer.speak(utterance)
    }
    
    func stopSpeech() {
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
        isPlaying = false
    }
    
    // MARK: - Mock Content Generation
    
    private func generateStoryTitle(topic: StoryTopic) -> String {
        // In a real app, this would use AI
        let titles = [
            StoryTopic.dragons: ["The Dragon's Secret", "Fire and Scale", "The Last Dragon Rider"],
            StoryTopic.space: ["Beyond the Stars", "The Lost Planet", "Cosmic Journey"],
            StoryTopic.fantasy: ["The Enchanted Forest", "Wizard's Apprentice", "Kingdom of Magic"],
            StoryTopic.adventure: ["Treasure Island", "The Mountain's Peak", "Journey to the Unknown"],
            StoryTopic.family: ["Home Sweet Home", "Family Reunion", "The Secret Recipe"]
        ]
        
        return titles[topic]?.randomElement() ?? "My Amazing Story"
    }
    
    private func generateStoryContent(topic: StoryTopic, length: StoryLength) -> String {
        // In a real app, this would use AI
        // This is just a placeholder with lorem ipsum text of appropriate length
        let wordCount = length.wordCount
        let paragraphs = Int(wordCount / 100) + 1
        
        var content = ""
        for _ in 0..<paragraphs {
            content += "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.\n\n"
        }
        
        return content
    }
    
    private func generateStoryContinuation(story: Story) -> String {
        // In a real app, this would use AI
        return "The adventure continued as our heroes ventured deeper into the unknown territory. New challenges awaited them at every turn, testing their courage and determination. Would they find what they were looking for, or would the journey itself reveal something even more valuable? Only time would tell as they pressed forward, guided by nothing but hope and the faint light of distant stars."
    }
    
    // MARK: - Story Management
    
    func loadUserStories(userId: String) {
        // In a real app, this would load from a database or API
        // For now, we'll create some mock stories
        let mockStories = [
            Story(
                userId: userId,
                title: "The Dragon's Secret",
                content: "Once upon a time, in a land far away, there lived a mighty dragon who guarded a precious secret...",
                topic: .dragons,
                lengthMinutes: .short
            ),
            Story(
                userId: userId,
                title: "Journey to Mars",
                content: "The spacecraft hummed quietly as it approached the red planet. After months of travel, the crew was finally about to make history...",
                topic: .space,
                lengthMinutes: .medium,
                isComplete: false
            )
        ]
        
        userStories = mockStories
    }
    
    func deleteStory(at indexSet: IndexSet) {
        userStories.remove(atOffsets: indexSet)
    }
}