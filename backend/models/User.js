const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  email: {
    type: String,
    required: true,
    unique: true,
    lowercase: true,
    trim: true,
  },
  name: {
    type: String,
    required: true,
    trim: true,
  },
  provider: {
    type: String,
    required: true,
    default: 'google',
    enum: ['google'],
  },
  provider_id: {
    type: String,
    required: true,
    unique: true,
  },
  created_at: {
    type: Date,
    default: Date.now,
  },
  last_reflection_at: {
    type: Date,
    default: null,
  },
  settings: {
    reminder_time: {
      type: String,
      default: '09:00',
    },
    voice_enabled: {
      type: Boolean,
      default: true,
    },
    theme: {
      type: String,
      default: 'light',
      enum: ['light', 'dark'],
    },
  },
});

// Indexes
userSchema.index({ email: 1 });
userSchema.index({ provider_id: 1 });

const User = mongoose.model('User', userSchema);

module.exports = User;


