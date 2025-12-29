const mongoose = require('mongoose');

const reflectionSchema = new mongoose.Schema({
  user_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    index: true,
  },
  prompt: {
    type: String,
    required: true,
    trim: true,
  },
  response_text: {
    type: String,
    required: true,
    trim: true,
  },
  response_audio_url: {
    type: String,
    default: null,
  },
  themes: {
    type: [String],
    default: [],
  },
  word_count: {
    type: Number,
    default: 0,
  },
  created_at: {
    type: Date,
    default: Date.now,
    index: true,
  },
  synced_at: {
    type: Date,
    default: Date.now,
  },
  local_id: {
    type: String,
    default: null,
    index: true,
  },
});

// Indexes for efficient queries
reflectionSchema.index({ user_id: 1, created_at: -1 });
reflectionSchema.index({ user_id: 1, local_id: 1 });

const Reflection = mongoose.model('Reflection', reflectionSchema);

module.exports = Reflection;


