# TikTok Manager App

A full-stack web application for managing TikTok content integration.

## Features

- TikTok OAuth authentication
- View TikTok user profile information
- Fetch and display user's TikTok videos
- Clean, modern UI with React

## Tech Stack

**Backend:**
- Node.js with Express.js
- TikTok API integration
- RESTful API design

**Frontend:**
- React.js
- Modern CSS styling
- Responsive design

## Getting Started

### Prerequisites

- Node.js (v14 or higher)
- npm or yarn
- TikTok Developer Account

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd New-App-vs
```

2. Install backend dependencies:
```bash
npm install
```

3. Install frontend dependencies:
```bash
cd frontend
npm install
```

4. Configure environment variables:
   - Copy `.env` and fill in your TikTok API credentials
   - Get credentials from [TikTok Developers](https://developers.tiktok.com/)

### Running the Application

**Start the backend server:**
```bash
npm start
```

**Start the frontend (in a new terminal):**
```bash
cd frontend
npm start
```

The backend runs on `http://localhost:5000`
The frontend runs on `http://localhost:3000`

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/tiktok/auth` | Initiate TikTok OAuth |
| GET | `/api/tiktok/callback` | OAuth callback handler |
| GET | `/api/tiktok/user` | Get user profile |
| GET | `/api/tiktok/videos` | Get user's videos |

## Project Structure

```
New-App-vs/
├── backend/
│   ├── server.js          # Server entry point
│   ├── app.js             # Express app config
│   ├── controllers/       # Route handlers
│   ├── routes/            # API routes
│   ├── services/          # Business logic
│   └── models/            # Data models
├── frontend/
│   ├── public/
│   └── src/
│       ├── App.js
│       └── components/
└── package.json
```

## License

MIT
