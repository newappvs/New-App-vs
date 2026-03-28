const express = require('express');
const router = express.Router();
const tiktokController = require('../controllers/tiktokController');

// Authentication routes
router.get('/auth', tiktokController.getAuthUrl);
router.get('/callback', tiktokController.handleCallback);
router.get('/check-auth', tiktokController.checkAuth);
router.post('/logout', tiktokController.logout);

// Data routes
router.get('/user', tiktokController.getUserInfo);
router.get('/videos', tiktokController.getUserVideos);

module.exports = router;
