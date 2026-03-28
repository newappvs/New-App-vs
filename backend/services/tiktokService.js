const axios = require('axios');

const TIKTOK_AUTH_URL = 'https://www.tiktok.com/v2/auth/authorize/';
const TIKTOK_TOKEN_URL = 'https://open.tiktokapis.com/v2/oauth/token/';
const TIKTOK_API_BASE = 'https://open.tiktokapis.com/v2';

class TikTokService {
  constructor() {
    this.clientKey = process.env.TIKTOK_CLIENT_KEY;
    this.clientSecret = process.env.TIKTOK_CLIENT_SECRET;
    this.redirectUri = process.env.TIKTOK_REDIRECT_URI;
  }

  // Generate OAuth authorization URL
  getAuthorizationUrl(state) {
    const scope = 'user.info.basic,video.list';
    const params = new URLSearchParams({
      client_key: this.clientKey,
      scope: scope,
      response_type: 'code',
      redirect_uri: this.redirectUri,
      state: state
    });
    return `${TIKTOK_AUTH_URL}?${params.toString()}`;
  }

  // Exchange authorization code for access token
  async getAccessToken(code) {
    try {
      const response = await axios.post(TIKTOK_TOKEN_URL, {
        client_key: this.clientKey,
        client_secret: this.clientSecret,
        code: code,
        grant_type: 'authorization_code',
        redirect_uri: this.redirectUri
      }, {
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded'
        }
      });
      return response.data;
    } catch (error) {
      throw new Error(`Failed to get access token: ${error.message}`);
    }
  }

  // Refresh access token
  async refreshAccessToken(refreshToken) {
    try {
      const response = await axios.post(TIKTOK_TOKEN_URL, {
        client_key: this.clientKey,
        client_secret: this.clientSecret,
        grant_type: 'refresh_token',
        refresh_token: refreshToken
      }, {
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded'
        }
      });
      return response.data;
    } catch (error) {
      throw new Error(`Failed to refresh token: ${error.message}`);
    }
  }

  // Get user information
  async getUserInfo(accessToken) {
    try {
      const response = await axios.get(`${TIKTOK_API_BASE}/user/info/`, {
        params: {
          fields: 'open_id,union_id,avatar_url,display_name,bio_description,profile_deep_link,is_verified,follower_count,following_count,likes_count,video_count'
        },
        headers: {
          'Authorization': `Bearer ${accessToken}`
        }
      });
      return response.data;
    } catch (error) {
      throw new Error(`Failed to get user info: ${error.message}`);
    }
  }

  // Get user's videos
  async getUserVideos(accessToken, cursor = null, maxCount = 20) {
    try {
      const params = {
        fields: 'id,title,video_description,duration,cover_image_url,embed_link,create_time,share_url,view_count,like_count,comment_count,share_count'
      };

      if (cursor) {
        params.cursor = cursor;
      }
      params.max_count = maxCount;

      const response = await axios.post(`${TIKTOK_API_BASE}/video/list/`, params, {
        headers: {
          'Authorization': `Bearer ${accessToken}`,
          'Content-Type': 'application/json'
        }
      });
      return response.data;
    } catch (error) {
      throw new Error(`Failed to get videos: ${error.message}`);
    }
  }
}

module.exports = new TikTokService();
