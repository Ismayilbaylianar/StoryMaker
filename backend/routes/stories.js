const express = require('express');
const { body, validationResult } = require('express-validator');
const Story = require('../models/Story');
const auth = require('../middleware/auth');
const { generateStory } = require('../services/aiService');

const router = express.Router();

// @route   GET /api/stories
// @desc    Get user's stories with optional filters
// @access  Private
router.get('/', auth, async (req, res) => {
  try {
    const { topic, search, page = 1, limit = 10 } = req.query;
    
    const query = { author: req.user._id };
    
    // Add topic filter
    if (topic && topic !== 'All') {
      query.topic = topic;
    }
    
    // Add search functionality
    if (search) {
      query.$text = { $search: search };
    }
    
    const stories = await Story.find(query)
      .sort({ createdAt: -1 })
      .limit(limit * 1)
      .skip((page - 1) * limit)
      .populate('author', 'username');
    
    const total = await Story.countDocuments(query);
    
    res.json({
      stories,
      totalPages: Math.ceil(total / limit),
      currentPage: page,
      total
    });
  } catch (error) {
    console.error('Get stories error:', error);
    res.status(500).json({ error: 'Server error fetching stories' });
  }
});

// @route   GET /api/stories/public
// @desc    Get public stories
// @access  Public
router.get('/public', async (req, res) => {
  try {
    const { topic, search, page = 1, limit = 10 } = req.query;
    
    const query = { isPublic: true };
    
    if (topic && topic !== 'All') {
      query.topic = topic;
    }
    
    if (search) {
      query.$text = { $search: search };
    }
    
    const stories = await Story.find(query)
      .sort({ createdAt: -1, likes: -1 })
      .limit(limit * 1)
      .skip((page - 1) * limit)
      .populate('author', 'username')
      .select('-likedBy');
    
    const total = await Story.countDocuments(query);
    
    res.json({
      stories,
      totalPages: Math.ceil(total / limit),
      currentPage: page,
      total
    });
  } catch (error) {
    console.error('Get public stories error:', error);
    res.status(500).json({ error: 'Server error fetching public stories' });
  }
});

// @route   GET /api/stories/:id
// @desc    Get single story
// @access  Private
router.get('/:id', auth, async (req, res) => {
  try {
    const story = await Story.findById(req.params.id).populate('author', 'username');
    
    if (!story) {
      return res.status(404).json({ error: 'Story not found' });
    }
    
    // Check if user owns the story or if it's public
    if (story.author._id.toString() !== req.user._id.toString() && !story.isPublic) {
      return res.status(403).json({ error: 'Access denied' });
    }
    
    res.json({ story });
  } catch (error) {
    console.error('Get story error:', error);
    res.status(500).json({ error: 'Server error fetching story' });
  }
});

// @route   POST /api/stories/generate
// @desc    Generate a new story using AI
// @access  Private
router.post('/generate', [
  auth,
  body('topic').isIn(['Adventure', 'Mystery', 'Fantasy', 'Romance', 'Sci-Fi', 'Horror', 'Comedy', 'Drama'])
    .withMessage('Invalid topic'),
  body('length').isIn(['Short', 'Medium', 'Long']).withMessage('Invalid length'),
  body('customPrompt').optional().isLength({ max: 500 }).withMessage('Custom prompt too long')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { topic, length, customPrompt } = req.body;
    
    // Generate story using AI service
    const generatedContent = await generateStory(topic, length, customPrompt);
    
    // Create story in database
    const story = new Story({
      title: generatedContent.title,
      content: generatedContent.content,
      topic,
      length,
      author: req.user._id,
      aiGenerated: true,
      generationPrompt: customPrompt || `Generate a ${length.toLowerCase()} ${topic.toLowerCase()} story`
    });
    
    await story.save();
    await story.populate('author', 'username');
    
    res.status(201).json({
      message: 'Story generated successfully',
      story
    });
  } catch (error) {
    console.error('Generate story error:', error);
    res.status(500).json({ error: 'Server error generating story' });
  }
});

// @route   POST /api/stories
// @desc    Create a new story manually
// @access  Private
router.post('/', [
  auth,
  body('title').isLength({ min: 1, max: 200 }).withMessage('Title must be 1-200 characters'),
  body('content').isLength({ min: 10, max: 10000 }).withMessage('Content must be 10-10000 characters'),
  body('topic').isIn(['Adventure', 'Mystery', 'Fantasy', 'Romance', 'Sci-Fi', 'Horror', 'Comedy', 'Drama'])
    .withMessage('Invalid topic'),
  body('length').isIn(['Short', 'Medium', 'Long']).withMessage('Invalid length')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { title, content, topic, length, isPublic = false, tags = [] } = req.body;
    
    const story = new Story({
      title,
      content,
      topic,
      length,
      author: req.user._id,
      isPublic,
      tags,
      aiGenerated: false
    });
    
    await story.save();
    await story.populate('author', 'username');
    
    res.status(201).json({
      message: 'Story created successfully',
      story
    });
  } catch (error) {
    console.error('Create story error:', error);
    res.status(500).json({ error: 'Server error creating story' });
  }
});

// @route   PUT /api/stories/:id
// @desc    Update a story
// @access  Private
router.put('/:id', auth, async (req, res) => {
  try {
    const story = await Story.findById(req.params.id);
    
    if (!story) {
      return res.status(404).json({ error: 'Story not found' });
    }
    
    // Check ownership
    if (story.author.toString() !== req.user._id.toString()) {
      return res.status(403).json({ error: 'Access denied' });
    }
    
    const { title, content, isPublic, tags } = req.body;
    
    if (title) story.title = title;
    if (content) story.content = content;
    if (isPublic !== undefined) story.isPublic = isPublic;
    if (tags) story.tags = tags;
    
    await story.save();
    await story.populate('author', 'username');
    
    res.json({
      message: 'Story updated successfully',
      story
    });
  } catch (error) {
    console.error('Update story error:', error);
    res.status(500).json({ error: 'Server error updating story' });
  }
});

// @route   DELETE /api/stories/:id
// @desc    Delete a story
// @access  Private
router.delete('/:id', auth, async (req, res) => {
  try {
    const story = await Story.findById(req.params.id);
    
    if (!story) {
      return res.status(404).json({ error: 'Story not found' });
    }
    
    // Check ownership
    if (story.author.toString() !== req.user._id.toString()) {
      return res.status(403).json({ error: 'Access denied' });
    }
    
    await Story.findByIdAndDelete(req.params.id);
    
    res.json({ message: 'Story deleted successfully' });
  } catch (error) {
    console.error('Delete story error:', error);
    res.status(500).json({ error: 'Server error deleting story' });
  }
});

// @route   POST /api/stories/:id/like
// @desc    Like/unlike a story
// @access  Private
router.post('/:id/like', auth, async (req, res) => {
  try {
    const story = await Story.findById(req.params.id);
    
    if (!story) {
      return res.status(404).json({ error: 'Story not found' });
    }
    
    const userId = req.user._id;
    const isLiked = story.likedBy.includes(userId);
    
    if (isLiked) {
      // Unlike
      story.likedBy.pull(userId);
      story.likes = Math.max(0, story.likes - 1);
    } else {
      // Like
      story.likedBy.push(userId);
      story.likes += 1;
    }
    
    await story.save();
    
    res.json({
      message: isLiked ? 'Story unliked' : 'Story liked',
      likes: story.likes,
      isLiked: !isLiked
    });
  } catch (error) {
    console.error('Like story error:', error);
    res.status(500).json({ error: 'Server error liking story' });
  }
});

module.exports = router;