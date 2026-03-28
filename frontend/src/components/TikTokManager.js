import React, { useState, useEffect } from 'react';

function TikTokManager({ isAuthenticated, user, sessionId, loading, onLogin, apiBase }) {
  const [videos, setVideos] = useState([]);
  const [videosLoading, setVideosLoading] = useState(false);
  const [cursor, setCursor] = useState(null);
  const [hasMore, setHasMore] = useState(false);

  useEffect(() => {
    if (isAuthenticated && sessionId) {
      fetchVideos();
    }
  }, [isAuthenticated, sessionId]);

  const fetchVideos = async (loadMore = false) => {
    setVideosLoading(true);
    try {
      const url = new URL(`${apiBase}/tiktok/videos`);
      if (loadMore && cursor) {
        url.searchParams.set('cursor', cursor);
      }

      const response = await fetch(url, {
        headers: {
          'X-Session-Id': sessionId
        }
      });
      const data = await response.json();

      if (data.data && data.data.videos) {
        if (loadMore) {
          setVideos(prev => [...prev, ...data.data.videos]);
        } else {
          setVideos(data.data.videos);
        }
        setCursor(data.data.cursor);
        setHasMore(data.data.has_more);
      }
    } catch (err) {
      console.error('Failed to fetch videos:', err);
    } finally {
      setVideosLoading(false);
    }
  };

  const formatNumber = (num) => {
    if (!num) return '0';
    if (num >= 1000000) {
      return (num / 1000000).toFixed(1) + 'M';
    }
    if (num >= 1000) {
      return (num / 1000).toFixed(1) + 'K';
    }
    return num.toString();
  };

  if (loading) {
    return (
      <div className="loading">
        <div className="spinner"></div>
        <p style={{ marginTop: '1rem' }}>Loading...</p>
      </div>
    );
  }

  if (!isAuthenticated) {
    return (
      <div className="welcome-section">
        <h1>TikTok Manager</h1>
        <p>Connect your TikTok account to view and manage your content</p>
        <button className="btn btn-primary" onClick={onLogin}>
          Connect with TikTok
        </button>
      </div>
    );
  }

  return (
    <div className="tiktok-manager">
      {user && (
        <div className="profile-section">
          <div className="card profile-card">
            {user.avatar_url && (
              <img
                src={user.avatar_url}
                alt={user.display_name}
                className="profile-avatar"
              />
            )}
            <h2 className="profile-name">
              {user.display_name}
              {user.is_verified && <span title="Verified"> ✓</span>}
            </h2>
            {user.bio_description && (
              <p className="profile-bio">{user.bio_description}</p>
            )}
            <div className="profile-stats">
              <div className="stat">
                <div className="stat-value">{formatNumber(user.follower_count)}</div>
                <div className="stat-label">Followers</div>
              </div>
              <div className="stat">
                <div className="stat-value">{formatNumber(user.following_count)}</div>
                <div className="stat-label">Following</div>
              </div>
              <div className="stat">
                <div className="stat-value">{formatNumber(user.likes_count)}</div>
                <div className="stat-label">Likes</div>
              </div>
              <div className="stat">
                <div className="stat-value">{formatNumber(user.video_count)}</div>
                <div className="stat-label">Videos</div>
              </div>
            </div>
            {user.profile_deep_link && (
              <a
                href={user.profile_deep_link}
                target="_blank"
                rel="noopener noreferrer"
                className="btn btn-secondary"
                style={{ marginTop: '1rem', display: 'inline-block' }}
              >
                View on TikTok
              </a>
            )}
          </div>
        </div>
      )}

      <div className="videos-section">
        <h2>Your Videos</h2>

        {videos.length === 0 && !videosLoading ? (
          <div className="card" style={{ textAlign: 'center', padding: '2rem' }}>
            <p>No videos found</p>
          </div>
        ) : (
          <>
            <div className="videos-grid">
              {videos.map((video) => (
                <a
                  key={video.id}
                  href={video.share_url}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="video-card"
                  style={{ textDecoration: 'none', color: 'inherit' }}
                >
                  {video.cover_image_url && (
                    <img
                      src={video.cover_image_url}
                      alt={video.title || 'TikTok video'}
                      className="video-thumbnail"
                    />
                  )}
                  <div className="video-info">
                    <h3 className="video-title">
                      {video.title || video.video_description || 'Untitled'}
                    </h3>
                    <div className="video-stats">
                      <span>{formatNumber(video.view_count)} views</span>
                      <span>{formatNumber(video.like_count)} likes</span>
                      <span>{formatNumber(video.comment_count)} comments</span>
                    </div>
                  </div>
                </a>
              ))}
            </div>

            {videosLoading && (
              <div className="loading" style={{ padding: '2rem' }}>
                <div className="spinner"></div>
              </div>
            )}

            {hasMore && !videosLoading && (
              <div style={{ textAlign: 'center', marginTop: '2rem' }}>
                <button
                  className="btn btn-secondary"
                  onClick={() => fetchVideos(true)}
                >
                  Load More
                </button>
              </div>
            )}
          </>
        )}
      </div>
    </div>
  );
}

export default TikTokManager;
