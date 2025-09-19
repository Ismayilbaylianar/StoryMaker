# StoryMaker - AI-Powered Story Creation App

A full-stack iOS application that uses AI to generate creative stories with text-to-speech narration and dark/light mode support.

## 🌟 Features

### iOS App Features
- **AI Story Generation**: Create stories using OpenAI with different topics and lengths
- **Text-to-Speech**: Enhanced storyteller voice with mature male narrator settings
- **Dark/Light Mode**: Toggle between themes with user preference persistence
- **User Authentication**: Secure login and registration system
- **Story Library**: Browse, search, and manage your story collection
- **Story Sharing**: Share stories publicly and like others' stories
- **User Profiles**: Manage preferences and view statistics

### Backend API Features
- **RESTful API**: Complete backend with authentication and story management
- **MongoDB Database**: Persistent storage for users and stories
- **JWT Authentication**: Secure token-based authentication
- **AI Integration**: OpenAI GPT-3.5 for story generation
- **Search & Filter**: Full-text search and topic-based filtering
- **Analytics**: User dashboard with story statistics

## 🏗️ Architecture

### Frontend (iOS)
- **SwiftUI**: Modern declarative UI framework
- **MVVM Pattern**: Clean architecture with ViewModels
- **Combine Framework**: Reactive programming for data flow
- **AVFoundation**: Text-to-speech functionality

### Backend (Node.js)
- **Express.js**: Web framework for API endpoints
- **MongoDB**: NoSQL database with Mongoose ODM
- **JWT**: JSON Web Tokens for authentication
- **OpenAI API**: AI-powered story generation
- **bcryptjs**: Password hashing and security

## 📱 iOS App Structure

```
StoryMaker/
├── Models/
│   ├── Story.swift          # Story data model
│   └── User.swift           # User data model
├── ViewModels/
│   ├── AuthViewModel.swift  # Authentication logic
│   ├── StoryViewModel.swift # Story management logic
│   └── ThemeManager.swift   # Theme management
├── Views/
│   ├── Auth/               # Login/Register screens
│   ├── Library/            # Story library views
│   ├── Main/               # Main tab navigation
│   ├── Profile/            # User profile views
│   └── Story/              # Story creation/detail views
└── StoryMakerApp.swift     # Main app entry point
```

## 🖥️ Backend Structure

```
backend/
├── models/
│   ├── User.js             # User database schema
│   └── Story.js            # Story database schema
├── routes/
│   ├── auth.js             # Authentication endpoints
│   ├── stories.js          # Story management endpoints
│   └── users.js            # User profile endpoints
├── middleware/
│   └── auth.js             # JWT authentication middleware
├── services/
│   └── aiService.js        # OpenAI integration
└── server.js               # Main server file
```

## 🚀 Getting Started

### Prerequisites
- Xcode 14+ (for iOS development)
- Node.js 16+ (for backend)
- MongoDB (local or MongoDB Atlas)
- OpenAI API key

### Backend Setup

1. **Navigate to backend directory**:
   ```bash
   cd backend
   ```

2. **Install dependencies**:
   ```bash
   npm install
   ```

3. **Configure environment**:
   ```bash
   cp .env.example .env
   ```
   
   Edit `.env` with your settings:
   ```env
   MONGODB_URI=mongodb://localhost:27017/storymaker
   JWT_SECRET=your-super-secret-jwt-key
   OPENAI_API_KEY=your-openai-api-key
   PORT=3000
   ```

4. **Start the server**:
   ```bash
   npm run dev
   ```

### iOS App Setup

1. **Open Xcode project**:
   ```bash
   open "Story Maker/Story Maker.xcodeproj"
   ```

2. **Update API configuration** (if connecting to backend):
   - Update API base URL in network service files
   - Configure authentication endpoints

3. **Build and run**:
   - Select your target device/simulator
   - Press Cmd+R to build and run

## 🎯 Usage

### Creating Stories
1. Open the app and register/login
2. Navigate to the "Create" tab
3. Select story topic (Adventure, Mystery, Fantasy, etc.)
4. Choose story length (Short, Medium, Long)
5. Tap "Generate Story" to create with AI
6. Listen to the story with enhanced text-to-speech

### Managing Preferences
1. Go to "Profile" tab
2. Toggle dark/light mode
3. Adjust voice settings if needed
4. View your story statistics

### Story Library
1. Browse your created stories in "Library" tab
2. Search stories by title or content
3. Filter by topic
4. Share stories publicly or keep them private

## 🔧 API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user
- `GET /api/auth/me` - Get current user
- `PUT /api/auth/preferences` - Update preferences

### Stories
- `GET /api/stories` - Get user's stories
- `POST /api/stories/generate` - Generate story with AI
- `POST /api/stories` - Create story manually
- `GET /api/stories/:id` - Get single story
- `PUT /api/stories/:id` - Update story
- `DELETE /api/stories/:id` - Delete story
- `POST /api/stories/:id/like` - Like/unlike story

### Users
- `GET /api/users/profile` - Get profile with stats
- `PUT /api/users/profile` - Update profile
- `GET /api/users/dashboard` - Get dashboard data

## 🎨 Themes

The app supports both dark and light modes:
- **Light Mode**: Clean, bright interface
- **Dark Mode**: Easy on the eyes for night reading
- **Automatic**: Follows system preference
- **Manual Toggle**: Switch anytime in Profile tab

## 🔊 Voice Features

Enhanced text-to-speech with storyteller characteristics:
- **Voice**: Mature male narrator
- **Speed**: 0.85x for comfortable listening
- **Pitch**: 0.9x for deeper tone
- **Volume**: 0.8 for optimal clarity
- **Pauses**: Natural punctuation breaks

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- OpenAI for GPT-3.5 API
- Apple for SwiftUI framework
- MongoDB for database solutions
- Express.js community for backend framework

## 📞 Support

For support, email support@storymaker.app or create an issue in this repository.

---

**StoryMaker** - Where AI meets creativity! 🚀📚