const express = require('express');
const multer = require('multer');
const { authenticateToken } = require('../middleware/auth');
const AWS = require('aws-sdk');
const path = require('path');

const router = express.Router();
router.use(authenticateToken);

// Configure AWS S3
const s3 = new AWS.S3({
  accessKeyId: process.env.AWS_ACCESS_KEY_ID,
  secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY,
  region: process.env.AWS_REGION,
});

// Configure multer for memory storage
const upload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB max
  },
  fileFilter: (req, file, cb) => {
    // Accept audio files
    const allowedMimes = ['audio/mpeg', 'audio/mp3', 'audio/wav', 'audio/aac', 'audio/ogg'];
    if (allowedMimes.includes(file.mimetype)) {
      cb(null, true);
    } else {
      cb(new Error('Invalid file type. Only audio files are allowed.'));
    }
  },
});

// Upload audio file
router.post('/audio', upload.single('audio'), async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ error: 'No audio file provided' });
    }

    // Generate unique filename
    const fileExtension = path.extname(req.file.originalname) || '.mp3';
    const fileName = `audio/${req.userId}/${Date.now()}${fileExtension}`;

    // Upload to S3
    const params = {
      Bucket: process.env.AWS_S3_BUCKET,
      Key: fileName,
      Body: req.file.buffer,
      ContentType: req.file.mimetype,
      ACL: 'private', // Private by default
    };

    const result = await s3.upload(params).promise();

    res.json({
      url: result.Location,
      key: result.Key,
      size: req.file.size,
    });
  } catch (error) {
    console.error('Upload error:', error);
    res.status(500).json({ error: 'Failed to upload audio file' });
  }
});

// Get signed URL for audio playback (temporary access)
router.get('/audio/:key', async (req, res) => {
  try {
    const { key } = req.params;
    const decodedKey = decodeURIComponent(key);

    // Verify the key belongs to the user
    if (!decodedKey.startsWith(`audio/${req.userId}/`)) {
      return res.status(403).json({ error: 'Access denied' });
    }

    // Generate signed URL (valid for 1 hour)
    const params = {
      Bucket: process.env.AWS_S3_BUCKET,
      Key: decodedKey,
      Expires: 3600, // 1 hour
    };

    const url = s3.getSignedUrl('getObject', params);

    res.json({ url });
  } catch (error) {
    console.error('Get signed URL error:', error);
    res.status(500).json({ error: 'Failed to generate signed URL' });
  }
});

module.exports = router;


