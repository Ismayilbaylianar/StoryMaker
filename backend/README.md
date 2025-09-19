# StoryMaker Backend API

A Node.js/Express backend API for the StoryMaker iOS app, providing user authentication, story management, and AI-powered story generation.

## Features

- **User Authentication**: JWT-based authentication with registration and login
- **Story Management**: CRUD operations for stories with search and filtering
- **AI Story Generation**: OpenAI integration for automated story creation
- **User Preferences**: Dark/light mode and voice settings management
- **Public Stories**: Share stories publicly with like functionality
- **Search & Filter**: Full-text search and topic-based filtering

## Tech Stack

- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: MongoDB with Mongoose ODM
- **Authentication**: JWT (JSON Web Tokens)
- **AI Integration**: OpenAI GPT-3.5-turbo
- **Validation**: express-validator
- **Security**: bcryptjs for password hashing

## Installation

1. **Clone and navigate to backend directory**:
   ```bash
   cd backend
   ```

2. **Install dependencies**:
   ```bash
   npm install
   ```

3. **Set up environment variables**:
   ```bash
   cp .env.example .env
   ```
   
   Edit `.env` file with your configuration:
   ```env
   MONGODB_URI=mongodb://localhost:27017/storymaker
   JWT_SECRET=your-super-secret-jwt-key
   OPENAI_API_KEY=your-openai-api-key
   PORT=3000
   ```

4. **Start MongoDB** (if running locally):
   ```bash
   mongod
   ```

5. **Run the server**:
   ```bash
   # Development mode with auto-restart
   npm run dev
   
   # Production mode
   npm start
   ```

## API Endpoints

### Authentication Routes (`/api/auth`)

#### POST `/api/auth/register`
Register a new user.
```json
{
  "username": "johndoe",
  "email": "john@example.com",
  "password": "password123"
}
```

#### POST `/api/auth/login`
Login user.
```json
{
  "email": "john@example.com",
  "password": "password123"
}
```

#### GET `/api/auth/me`
Get current user profile (requires authentication).

#### PUT `/api/auth/preferences`
Update user preferences (requires authentication).
```json
{
  "isDarkMode": true,
  "voiceSettings": {
    "rate": 0.85,
    "pitch": 0.9,
    "volume": 0.8
  }
}
```

### Story Routes (`/api/stories`)

#### GET `/api/stories`
Get user's stories with optional filters.
- Query params: `topic`, `search`, `page`, `limit`

#### GET `/api/stories/public`
Get public stories (no authentication required).
- Query params: `topic`, `search`, `page`, `limit`

#### GET `/api/stories/:id`
Get single story by ID.

#### POST `/api/stories/generate`
Generate a new story using AI (requires authentication).
```json
{
  "topic": "Adventure",
  "length": "Medium",
  "customPrompt": "Include a dragon and a brave knight"
}
```

#### POST `/api/stories`
Create a new story manually (requires authentication).
```json
{
  "title": "My Adventure",
  "content": "Once upon a time...",
  "topic": "Adventure",
  "length": "Short",
  "isPublic": false,
  "tags": ["adventure", "fantasy"]
}
```

#### PUT `/api/stories/:id`
Update a story (requires authentication and ownership).

#### DELETE `/api/stories/:id`
Delete a story (requires authentication and ownership).

#### POST `/api/stories/:id/like`
Like/unlike a story (requires authentication).

### User Routes (`/api/users`)

#### GET `/api/users/profile`
Get user profile with statistics.

#### PUT `/api/users/profile`
Update user profile.

#### GET `/api/users/dashboard`
Get user dashboard data with analytics.

#### DELETE `/api/users/account`
Delete user account and all associated data.

## Authentication

All protected routes require a JWT token in the Authorization header:
```
Authorization: Bearer <your-jwt-token>
```

## Story Topics

Available story topics:
- Adventure
- Mystery
- Fantasy
- Romance
- Sci-Fi
- Horror
- Comedy
- Drama

## Story Lengths

Available story lengths:
- Short (150-300 words)
- Medium (400-700 words)
- Long (800-1200 words)

## Error Handling

The API returns consistent error responses:
```json
{
  "error": "Error message",
  "errors": [/* validation errors array */]
}
```

## Development

### Running Tests
```bash
npm test
```

### Code Structure
```
backend/
├── models/          # Database models
├── routes/          # API route handlers
├── middleware/      # Custom middleware
├── services/        # Business logic services
├── server.js        # Main server file
└── package.json     # Dependencies and scripts
```

## Deployment

1. Set up MongoDB database (MongoDB Atlas recommended)
2. Configure environment variables for production
3. Deploy to your preferred platform (Heroku, AWS, etc.)
4. Update iOS app to use production API URL

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

MIT License