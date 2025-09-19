import Foundation

struct Story: Identifiable, Codable {
    let id: String
    let userId: String
    let title: String
    var content: String
    let topic: StoryTopic
    let lengthMinutes: StoryLength
    let createdAt: Date
    var updatedAt: Date
    var isComplete: Bool
    
    init(id: String = UUID().uuidString, 
         userId: String,
         title: String,
         content: String,
         topic: StoryTopic,
         lengthMinutes: StoryLength,
         createdAt: Date = Date(),
         updatedAt: Date = Date(),
         isComplete: Bool = false) {
        self.id = id
        self.userId = userId
        self.title = title
        self.content = content
        self.topic = topic
        self.lengthMinutes = lengthMinutes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isComplete = isComplete
    }
}

enum StoryLength: Int, CaseIterable, Identifiable, Codable {
    case short = 5      // 3-5 minutes
    case medium = 8     // 7-9 minutes
    case long = 15      // 12-15 minutes
    
    var id: Int { self.rawValue }
    
    var description: String {
        switch self {
        case .short: return "Short (3-5 minutes)"
        case .medium: return "Medium (7-9 minutes)"
        case .long: return "Long (12-15 minutes)"
        }
    }
    
    var wordCount: Int {
        // Average reading speed is about 200-250 words per minute
        // Using 225 words per minute as an average
        return self.rawValue * 225
    }
}