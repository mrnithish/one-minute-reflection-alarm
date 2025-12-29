const express = require('express');
const { body, validationResult } = require('express-validator');
const { authenticateToken } = require('../middleware/auth');
const Reflection = require('../models/Reflection');
const User = require('../models/User');

const router = express.Router();

// All routes require authentication
router.use(authenticateToken);

// Create reflection
router.post(
  '/',
  [
    body('prompt').trim().notEmpty().withMessage('Prompt is required'),
    body('response_text').trim().notEmpty().withMessage('Response text is required'),
    body('local_id').optional().isString(),
  ],
  async (req, res) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { prompt, response_text, response_audio_url, themes, local_id } = req.body;
      const word_count = response_text.split(/\s+/).filter(word => word.length > 0).length;

      const reflection = new Reflection({
        user_id: req.userId,
        prompt,
        response_text,
        response_audio_url: response_audio_url || null,
        themes: themes || [],
        word_count,
        local_id: local_id || null,
      });

      await reflection.save();

      // Update user's last reflection time
      await User.findByIdAndUpdate(req.userId, {
        last_reflection_at: new Date(),
      });

      res.status(201).json({
        id: reflection._id,
        prompt: reflection.prompt,
        response_text: reflection.response_text,
        response_audio_url: reflection.response_audio_url,
        themes: reflection.themes,
        word_count: reflection.word_count,
        created_at: reflection.created_at,
        local_id: reflection.local_id,
      });
    } catch (error) {
      console.error('Create reflection error:', error);
      res.status(500).json({ error: 'Failed to create reflection' });
    }
  }
);

// Get all reflections for user (with pagination)
router.get('/', async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 50;
    const skip = (page - 1) * limit;

    const reflections = await Reflection.find({ user_id: req.userId })
      .sort({ created_at: -1 })
      .skip(skip)
      .limit(limit)
      .select('-__v');

    const total = await Reflection.countDocuments({ user_id: req.userId });

    res.json({
      reflections,
      pagination: {
        page,
        limit,
        total,
        pages: Math.ceil(total / limit),
      },
    });
  } catch (error) {
    console.error('Get reflections error:', error);
    res.status(500).json({ error: 'Failed to fetch reflections' });
  }
});

// Get single reflection
router.get('/:id', async (req, res) => {
  try {
    const reflection = await Reflection.findOne({
      _id: req.params.id,
      user_id: req.userId,
    }).select('-__v');

    if (!reflection) {
      return res.status(404).json({ error: 'Reflection not found' });
    }

    res.json(reflection);
  } catch (error) {
    console.error('Get reflection error:', error);
    res.status(500).json({ error: 'Failed to fetch reflection' });
  }
});

// Sync reflections (bulk create/update from offline cache)
router.post('/sync', async (req, res) => {
  try {
    const { reflections } = req.body; // Array of reflections with local_id

    if (!Array.isArray(reflections)) {
      return res.status(400).json({ error: 'Reflections must be an array' });
    }

    const synced = [];
    const errors = [];

    for (const reflectionData of reflections) {
      try {
        const { local_id, prompt, response_text, response_audio_url, themes, created_at } = reflectionData;

        // Check if already synced
        const existing = await Reflection.findOne({
          user_id: req.userId,
          local_id,
        });

        if (existing) {
          // Update if needed (latest wins)
          if (new Date(created_at) > existing.created_at) {
            existing.response_text = response_text;
            existing.response_audio_url = response_audio_url || existing.response_audio_url;
            existing.themes = themes || existing.themes;
            existing.word_count = response_text.split(/\s+/).filter(word => word.length > 0).length;
            existing.synced_at = new Date();
            await existing.save();
            synced.push({ local_id, id: existing._id, action: 'updated' });
          } else {
            synced.push({ local_id, id: existing._id, action: 'skipped' });
          }
        } else {
          // Create new
          const word_count = response_text.split(/\s+/).filter(word => word.length > 0).length;
          const reflection = new Reflection({
            user_id: req.userId,
            prompt,
            response_text,
            response_audio_url: response_audio_url || null,
            themes: themes || [],
            word_count,
            local_id,
            created_at: created_at ? new Date(created_at) : new Date(),
          });
          await reflection.save();
          synced.push({ local_id, id: reflection._id, action: 'created' });
        }
      } catch (error) {
        errors.push({ local_id: reflectionData.local_id, error: error.message });
      }
    }

    // Update user's last reflection time
    if (synced.length > 0) {
      await User.findByIdAndUpdate(req.userId, {
        last_reflection_at: new Date(),
      });
    }

    res.json({
      synced,
      errors,
      total: synced.length,
    });
  } catch (error) {
    console.error('Sync reflections error:', error);
    res.status(500).json({ error: 'Failed to sync reflections' });
  }
});

// Get recent prompts (for personalization)
router.get('/recent/prompts', async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 7;
    const reflections = await Reflection.find({ user_id: req.userId })
      .sort({ created_at: -1 })
      .limit(limit)
      .select('prompt created_at');

    res.json({ prompts: reflections.map(r => r.prompt) });
  } catch (error) {
    console.error('Get recent prompts error:', error);
    res.status(500).json({ error: 'Failed to fetch recent prompts' });
  }
});

// Delete reflection
router.delete('/:id', async (req, res) => {
  try {
    const reflection = await Reflection.findOneAndDelete({
      _id: req.params.id,
      user_id: req.userId,
    });

    if (!reflection) {
      return res.status(404).json({ error: 'Reflection not found' });
    }

    res.json({ message: 'Reflection deleted successfully' });
  } catch (error) {
    console.error('Delete reflection error:', error);
    res.status(500).json({ error: 'Failed to delete reflection' });
  }
});

module.exports = router;


