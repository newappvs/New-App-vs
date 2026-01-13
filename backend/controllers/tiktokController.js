const tiktokService = require('../services/tiktokService');
const crypto = require('crypto');

// In-memory token storage (use a database in production)
const tokenStore = new Map();

// Generate random state for OAuth
const generateState = () => crypto.randomBytes(16).toString('hex');

// Get authorization URL
const getAuthUrl = (req, res) => {
  try {
    const state = generateState();
    // Store state for validation (expires in 10 minutes)
    tokenStore.set(`state_${state}`, { created: Date.now() });

    const authUrl = tiktokService.getAuthorizationUrl(state);
    res.json({ authUrl, state });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// Handle OAuth callback
const handleCallback = async (req, res) => {
  try {
    const { code, state, error, error_description } = req.query;

    if (error) {
      return res.redirect(`${process.env.FRONTEND_URL}?error=${encodeURIComponent(error_description || error)}`);
    }

    // Validate state
    const storedState = tokenStore.get(`state_${state}`);
    if (!storedState) {
      return res.redirect(`${process.env.FRONTEND_URL}?error=Invalid state parameter`);
    }
    tokenStore.delete(`state_${state}`);

    // Exchange code for access token
    const tokenData = await tiktokService.getAccessToken(code);

    if (tokenData.error) {
      return res.redirect(`${process.env.FRONTEND_URL}?error=${encodeURIComponent(tokenData.error.message)}`);
    }

    // Store tokens (in production, use secure session or database)
    const sessionId = generateState();
    tokenStore.set(sessionId, {
      accessToken: tokenData.access_token,
      refreshToken: tokenData.refresh_token,
      expiresAt: Date.now() + (tokenData.expires_in * 1000),
      openId: tokenData.open_id
    });

    // Redirect to frontend with session
    res.redirect(`${process.env.FRONTEND_URL}?session=${sessionId}`);
  } catch (error) {
    res.redirect(`${process.env.FRONTEND_URL}?error=${encodeURIComponent(error.message)}`);
  }
};

// Get current user info
const getUserInfo = async (req, res) => {
  try {
    const sessionId = req.headers['x-session-id'];
    const session = tokenStore.get(sessionId);

    if (!session) {
      return res.status(401).json({ error: 'Not authenticated' });
    }

    // Check if token needs refresh
    if (Date.now() >= session.expiresAt - 60000) {
      const refreshedTokens = await tiktokService.refreshAccessToken(session.refreshToken);
      session.accessToken = refreshedTokens.access_token;
      session.refreshToken = refreshedTokens.refresh_token || session.refreshToken;
      session.expiresAt = Date.now() + (refreshedTokens.expires_in * 1000);
      tokenStore.set(sessionId, session);
    }

    const userInfo = await tiktokService.getUserInfo(session.accessToken);
    res.json(userInfo);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// Get user's videos
const getUserVideos = async (req, res) => {
  try {
    const sessionId = req.headers['x-session-id'];
    const session = tokenStore.get(sessionId);

    if (!session) {
      return res.status(401).json({ error: 'Not authenticated' });
    }

    const { cursor, maxCount } = req.query;
    const videos = await tiktokService.getUserVideos(
      session.accessToken,
      cursor,
      parseInt(maxCount) || 20
    );
    res.json(videos);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// Check authentication status
const checkAuth = (req, res) => {
  const sessionId = req.headers['x-session-id'];
  const session = tokenStore.get(sessionId);

  if (session && Date.now() < session.expiresAt) {
    res.json({ authenticated: true, openId: session.openId });
  } else {
    res.json({ authenticated: false });
  }
};

// Logout
const logout = (req, res) => {
  const sessionId = req.headers['x-session-id'];
  if (sessionId) {
    tokenStore.delete(sessionId);
  }
  res.json({ success: true });
};

module.exports = {
  getAuthUrl,
  handleCallback,
  getUserInfo,
  getUserVideos,
  checkAuth,
  logout
};
