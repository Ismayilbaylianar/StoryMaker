import Foundation

struct User: Codable, Identifiable {
    let id: String
    let email: String
    let username: String
    
    // For user preferences and settings
    var preferredTopics: [StoryTopic] = []
}

enum StoryTopic: String, Codable, CaseIterable, Identifiable {
    case dragons = "Dragons"
    case space = "Space"
    case fantasy = "Fantasy"
    case adventure = "Adventure"
    case family = "Family"
    
    var id: String { self.rawValue }
    
    var imageName: String {
        switch self {
        case .dragons: return "dragon"
        case .space: return "rocket"
        case .fantasy: return "wand.and.stars"
        case .adventure: return "map"
        case .family: return "person.3"
        }
    }
}