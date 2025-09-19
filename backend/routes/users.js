const express = require('express');
const { body, validationResult } = require('express-validator');
const User = require('../models/User');
const Story = require('../models/Story');
const auth = require('../middleware/auth');

const router = express.Router();

// @route   GET /api/users/profile
// @desc    Get user profile with statistics
// @access  Private
router.get('/profile', auth, async (req, res) => {
  try {
    const user = req.user;
    
    // Get user statistics
    const totalStories = await Story.countDocuments({ author: user._id });
    const publicStories = await Story.countDocuments({ author: user._id, isPublic: true });
    const totalLikes = await Story.aggregate([
      { $match: { author: user._id } },
      { $group: { _id: null, totalLikes: { $sum: '$likes' } } }
    ]);
    
    const stats = {
      totalStories,
      publicStories,
      totalLikes: totalLikes[0]?.totalLikes || 0
    };
    
    res.json({
      user,
      stats
    });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({ error: 'Server error fetching profile' });
  }
});

// @route   PUT /api/users/profile
// @desc    Update user profile
// @access  Private
router.put('/profile', [
  auth,
  body('username').optional().isLength({ min: 3, max: 30 }).withMessage('Username must be 3-30 characters'),
  body('email').optional().isEmail().withMessage('Please provide a valid email')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { username, email } = req.body;
    const userId = req.user._id;
    
    // Check if username or email already exists (excluding current user)
    if (username || email) {
      const query = { _id: { $ne: userId } };
      if (username) query.username = username;
      if (email) query.email = email;
      
      const existingUser = await User.findOne(query);
      if (existingUser) {
        return res.status(400).json({ 
          error: existingUser.username === username ? 'Username already taken' : 'Email already registered'
        });
      }
    }
    
    // Update user
    const updateData = {};
    if (username) updateData.username = username;
    if (email) updateData.email = email;
    
    const user = await User.findByIdAndUpdate(
      userId,
      { $set: updateData },
      { new: true }
    ).select('-password');
    
    res.json({
      message: 'Profile updated successfully',
      user
    });
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({ error: 'Server error updating profile' });
  }
});

// @route   GET /api/users/dashboard
// @desc    Get user dashboard data
// @access  Private
router.get('/dashboard', auth, async (req, res) => {
  try {
    const userId = req.user._id;
    
    // Get recent stories
    const recentStories = await Story.find({ author: userId })
      .sort({ createdAt: -1 })
      .limit(5)
      .select('title topic createdAt likes readingTime');
    
    // Get statistics by topic
    const storiesByTopic = await Story.aggregate([
      { $match: { author: userId } },
      { $group: { _id: '$topic', count: { $sum: 1 } } },
      { $sort: { count: -1 } }
    ]);
    
    // Get monthly story creation stats (last 6 months)
    const sixMonthsAgo = new Date();
    sixMonthsAgo.setMonth(sixMonthsAgo.getMonth() - 6);
    
    const monthlyStats = await Story.aggregate([
      { 
        $match: { 
          author: userId,
          createdAt: { $gte: sixMonthsAgo }
        }
      },
      {
        $group: {
          _id: {
            year: { $year: '$createdAt' },
            month: { $month: '$createdAt' }
          },
          count: { $sum: 1 }
        }
      },
      { $sort: { '_id.year': 1, '_id.month': 1 } }
    ]);
    
    res.json({
      recentStories,
      storiesByTopic,
      monthlyStats
    });
  } catch (error) {
    console.error('Get dashboard error:', error);
    res.status(500).json({ error: 'Server error fetching dashboard data' });
  }
});

// @route   DELETE /api/users/account
// @desc    Delete user account and all associated data
// @access  Private
router.delete('/account', auth, async (req, res) => {
  try {
    const userId = req.user._id;
    
    // Delete all user's stories
    await Story.deleteMany({ author: userId });
    
    // Remove user from liked stories
    await Story.updateMany(
      { likedBy: userId },
      { 
        $pull: { likedBy: userId },
        $inc: { likes: -1 }
      }
    );
    
    // Delete user account
    await User.findByIdAndDelete(userId);
    
    res.json({ message: 'Account deleted successfully' });
  } catch (error) {
    console.error('Delete account error:', error);
    res.status(500).json({ error: 'Server error deleting account' });
  }
});

module.exports = router;