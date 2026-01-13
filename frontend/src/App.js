import React, { useState, useEffect } from 'react';
import Navbar from './components/Navbar';
import Footer from './components/Footer';
import TikTokManager from './components/TikTokManager';

const API_BASE = process.env.REACT_APP_API_URL || 'http://localhost:5000/api';

function App() {
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [user, setUser] = useState(null);
  const [sessionId, setSessionId] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    // Check for session in URL params (after OAuth redirect)
    const params = new URLSearchParams(window.location.search);
    const session = params.get('session');
    const errorParam = params.get('error');

    if (errorParam) {
      setError(decodeURIComponent(errorParam));
      window.history.replaceState({}, '', '/');
    }

    if (session) {
      localStorage.setItem('tiktok_session', session);
      window.history.replaceState({}, '', '/');
    }

    // Check for existing session
    const storedSession = session || localStorage.getItem('tiktok_session');
    if (storedSession) {
      setSessionId(storedSession);
      checkAuth(storedSession);
    } else {
      setLoading(false);
    }
  }, []);

  const checkAuth = async (session) => {
    try {
      const response = await fetch(`${API_BASE}/tiktok/check-auth`, {
        headers: {
          'X-Session-Id': session
        }
      });
      const data = await response.json();

      if (data.authenticated) {
        setIsAuthenticated(true);
        fetchUserInfo(session);
      } else {
        localStorage.removeItem('tiktok_session');
        setSessionId(null);
        setLoading(false);
      }
    } catch (err) {
      console.error('Auth check failed:', err);
      setLoading(false);
    }
  };

  const fetchUserInfo = async (session) => {
    try {
      const response = await fetch(`${API_BASE}/tiktok/user`, {
        headers: {
          'X-Session-Id': session
        }
      });
      const data = await response.json();

      if (data.data && data.data.user) {
        setUser(data.data.user);
      }
    } catch (err) {
      console.error('Failed to fetch user info:', err);
    } finally {
      setLoading(false);
    }
  };

  const handleLogin = async () => {
    try {
      const response = await fetch(`${API_BASE}/tiktok/auth`);
      const data = await response.json();

      if (data.authUrl) {
        window.location.href = data.authUrl;
      }
    } catch (err) {
      setError('Failed to initiate login');
    }
  };

  const handleLogout = async () => {
    try {
      await fetch(`${API_BASE}/tiktok/logout`, {
        method: 'POST',
        headers: {
          'X-Session-Id': sessionId
        }
      });
    } catch (err) {
      console.error('Logout failed:', err);
    }

    localStorage.removeItem('tiktok_session');
    setSessionId(null);
    setIsAuthenticated(false);
    setUser(null);
  };

  return (
    <div className="app">
      <Navbar
        isAuthenticated={isAuthenticated}
        user={user}
        onLogout={handleLogout}
      />
      <main className="main-content">
        {error && (
          <div className="error">
            {error}
            <button
              onClick={() => setError(null)}
              className="btn btn-secondary"
              style={{ marginLeft: '1rem' }}
            >
              Dismiss
            </button>
          </div>
        )}
        <TikTokManager
          isAuthenticated={isAuthenticated}
          user={user}
          sessionId={sessionId}
          loading={loading}
          onLogin={handleLogin}
          apiBase={API_BASE}
        />
      </main>
      <Footer />
    </div>
  );
}

export default App;
