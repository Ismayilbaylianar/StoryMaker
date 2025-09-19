const mongoose = require('mongoose');

const storySchema = new mongoose.Schema({
  title: {
    type: String,
    required: true,
    trim: true,
    maxlength: 200
  },
  content: {
    type: String,
    required: true,
    maxlength: 10000
  },
  topic: {
    type: String,
    required: true,
    enum: ['Adventure', 'Mystery', 'Fantasy', 'Romance', 'Sci-Fi', 'Horror', 'Comedy', 'Drama']
  },
  length: {
    type: String,
    required: true,
    enum: ['Short', 'Medium', 'Long']
  },
  author: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  isPublic: {
    type: Boolean,
    default: false
  },
  likes: {
    type: Number,
    default: 0
  },
  likedBy: [{
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User'
  }],
  tags: [{
    type: String,
    trim: true
  }],
  aiGenerated: {
    type: Boolean,
    default: true
  },
  generationPrompt: {
    type: String,
    maxlength: 500
  },
  readingTime: {
    type: Number, // in minutes
    default: 0
  },
  createdAt: {
    type: Date,
    default: Date.now
  },
  updatedAt: {
    type: Date,
    default: Date.now
  }
});

// Calculate reading time based on content length
storySchema.pre('save', function(next) {
  if (this.isModified('content')) {
    const wordsPerMinute = 200;
    const wordCount = this.content.split(/\s+/).length;
    this.readingTime = Math.ceil(wordCount / wordsPerMinute);
  }
  this.updatedAt = Date.now();
  next();
});

// Index for search functionality
storySchema.index({ title: 'text', content: 'text', tags: 'text' });
storySchema.index({ author: 1, createdAt: -1 });
storySchema.index({ topic: 1, createdAt: -1 });
storySchema.index({ isPublic: 1, createdAt: -1 });

module.exports = mongoose.model('Story', storySchema);