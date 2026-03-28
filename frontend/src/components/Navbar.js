import React from 'react';

function Navbar({ isAuthenticated, user, onLogout }) {
  return (
    <nav className="navbar">
      <div className="navbar-brand">
        TikTok<span>Manager</span>
      </div>

      {isAuthenticated && user && (
        <div className="navbar-user">
          {user.avatar_url && (
            <img
              src={user.avatar_url}
              alt={user.display_name}
              className="navbar-avatar"
            />
          )}
          <span>{user.display_name}</span>
          <button className="btn btn-secondary" onClick={onLogout}>
            Logout
          </button>
        </div>
      )}
    </nav>
  );
}

export default Navbar;
