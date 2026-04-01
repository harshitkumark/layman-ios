# Layman 📰

**Business, tech & startups — made simple.**

Layman is an iOS news reader that takes complex business and technology news and rewrites it in simple, everyday language. Built with SwiftUI, powered by AI.

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| 🏠 **Smart News Feed** | Auto-fetched business & tech news from NewsData.io, rewritten in casual language |
| 🃏 **Swipeable Content Cards** | Each article is broken into 3 digestible summary cards (28-35 words each) |
| 🤖 **AI Chatbot (Ask Layman)** | Ask questions about any article — powered by Google Gemini 1.5 Flash |
| 🎙️ **Voice Input** | Functional speech-to-text in the chatbot using Apple's Speech framework |
| 🔖 **Save & Sync** | Bookmark articles to Supabase — synced across sessions |
| 🌙 **Dark Mode** | Full adaptive color system — every screen supports light & dark |
| 📳 **Haptic Feedback** | Tactile feedback on interactions (bookmarks, sends, tabs) |
| 🔥 **Reading Streaks** | Daily streak counter & total articles read — gamified engagement |
| 🔐 **Auth & Sessions** | Email/password auth via Supabase with persistent sessions |

---

## 📱 Screenshots

<p align="center">
  <img src="Screenshots/ss1.png" width="30%" alt="Saved Screen">
  <img src="Screenshots/ss2.png" width="30%" alt="Auth Screen">
  <img src="Screenshots/ss3.png" width="30%" alt="Profile Screen">
  <img src="Screenshots/ss4.png" width="30%" alt="Home Screen">
  <img src="Screenshots/ss5.png" width="30%" alt="Welcome Screen">
</p>

---

## 🏗️ Architecture

```
MVVM + Services
├── SwiftUI Views (7 screens)
├── ViewModels (@MainActor, ObservableObject)
├── Services (singletons for API, DB, Speech, Haptics)
└── Models (Codable, Identifiable)
```

### Project Structure

```
Layman/
├── LaymanApp.swift                  # App entry point
├── ContentView.swift                # Root: Welcome vs TabView routing
│
├── Models/
│   ├── Article.swift                # News article model
│   └── ChatMessage.swift            # Chat message model
│
├── Services/
│   ├── SupabaseService.swift        # Auth + saved articles CRUD
│   ├── NewsService.swift            # NewsData.io fetch + layman rewriting
│   ├── GeminiService.swift          # Google Gemini AI chat
│   ├── SpeechRecognizer.swift       # Speech-to-text (Apple Speech framework)
│   ├── HapticManager.swift          # Centralized haptic feedback
│   └── StreakManager.swift          # Daily reading streak tracker
│
├── ViewModels/
│   ├── AuthViewModel.swift          # Login/signup state
│   ├── HomeViewModel.swift          # News feed + search
│   ├── ArticleViewModel.swift       # Bookmark toggle
│   ├── ChatViewModel.swift          # AI chat + suggestions
│   └── SavedViewModel.swift         # Saved articles list
│
├── Views/
│   ├── Welcome/WelcomeView.swift    # Onboarding with swipe-to-start
│   ├── Auth/AuthView.swift          # Login / Sign Up form
│   ├── Home/
│   │   ├── HomeView.swift           # Main feed screen
│   │   ├── FeaturedCarousel.swift   # Auto-scrolling featured articles
│   │   └── ArticleRow.swift         # Article list item
│   ├── Article/
│   │   ├── ArticleDetailView.swift  # Full article with content cards
│   │   ├── ContentCard.swift        # Swipeable summary card
│   │   └── SafariView.swift         # In-app browser (SFSafariViewController)
│   ├── Chat/ChatView.swift          # AI chatbot sheet
│   ├── Saved/SavedView.swift        # Bookmarked articles
│   └── Profile/ProfileView.swift    # User profile + streak stats
│
├── Config/
│   ├── AppTheme.swift               # Color system (adaptive light/dark)
│   ├── Config.swift                 # API key reader from Secrets.plist
│   ├── Secrets.plist                # API keys (gitignored)
│   └── Secrets.xcconfig             # Build config (gitignored)
│
└── CLAUDE.md                        # AI context file used during development
```

---

## 🚀 Setup Instructions

### Prerequisites

- **Xcode 15+** (Swift 5.9+)
- **iOS 17+** deployment target
- macOS Sonoma or later recommended

### 1. Clone the Repository

```bash
git clone https://github.com/harshitkumark/layman-ios.git
cd Layman
```

### 2. Open in Xcode

```bash
open Layman.xcodeproj
```

### 3. Install Dependencies

The project uses **Swift Package Manager**. Xcode will automatically resolve packages on first open:

- [supabase-swift](https://github.com/supabase/supabase-swift) — Auth, Database, PostgREST

> If packages don't resolve automatically: **File → Packages → Resolve Package Versions**

### 4. Configure API Keys

Create a `Secrets.plist` file in `Layman/Config/` with the following keys:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>SUPABASE_URL</key>
    <string>YOUR_SUPABASE_PROJECT_URL</string>
    <key>SUPABASE_ANON_KEY</key>
    <string>YOUR_SUPABASE_ANON_KEY</string>
    <key>NEWSDATA_API_KEY</key>
    <string>YOUR_NEWSDATA_API_KEY</string>
    <key>GEMINI_API_KEY</key>
    <string>YOUR_GEMINI_API_KEY</string>
</dict>
</plist>
```

> ⚠️ **Make sure `Secrets.plist` has Target Membership checked for the Layman target in Xcode.**

#### Where to Get API Keys

| Key | Service | How to Get |
|-----|---------|------------|
| `SUPABASE_URL` | [Supabase](https://supabase.com) | Create project → Settings → API → Project URL |
| `SUPABASE_ANON_KEY` | [Supabase](https://supabase.com) | Create project → Settings → API → `anon` `public` key |
| `NEWSDATA_API_KEY` | [NewsData.io](https://newsdata.io) | Sign up → Dashboard → API Key |
| `GEMINI_API_KEY` | [Google AI Studio](https://aistudio.google.com/apikey) | Create API key (free tier available) |

### 5. Supabase Database Setup

Create a `saved_articles` table in your Supabase project with this SQL:

```sql
CREATE TABLE saved_articles (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    article_id TEXT NOT NULL,
    title TEXT NOT NULL,
    layman_title TEXT NOT NULL,
    description TEXT NOT NULL,
    layman_summary JSONB NOT NULL DEFAULT '[]',
    image_url TEXT,
    source_url TEXT NOT NULL,
    published_at TEXT NOT NULL,
    saved_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE(user_id, article_id)
);

-- Enable Row Level Security
ALTER TABLE saved_articles ENABLE ROW LEVEL SECURITY;

-- Users can only access their own saved articles
CREATE POLICY "Users can read own saved articles"
    ON saved_articles FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own saved articles"
    ON saved_articles FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own saved articles"
    ON saved_articles FOR DELETE
    USING (auth.uid() = user_id);
```

### 6. Build & Run

1. Select an **iPhone 14 Pro** (or similar) simulator
2. Press `⌘R` to build and run
3. Sign up with any email/password on the Auth screen

---

## 🎨 Design System

### Color Palette (Adaptive Light/Dark)

| Token | Light | Dark | Usage |
|-------|-------|------|-------|
| `accentOrange` | `#E8593C` | `#E8593C` | Buttons, highlights, active tabs |
| `screenBackground` | `#FAF7F2` | `#141416` | Page backgrounds |
| `cardBackground` | `#F5EDE0` | `#26262B` | Cards, input fields, search bars |
| `primaryText` | `#1A1A1A` | `#F2F2F2` | Headlines, body text |
| `secondaryText` | `#8A8A8A` | `#99999E` | Captions, placeholders |
| `borderDivider` | `#E0DDD8` | `#38383D` | Borders, separators |
| `botBubble` | `#E8593C` 15% | `#E8593C` 20% | AI chat response bubbles |

### Typography

- **Logo**: `.largeTitle`, `.bold`
- **Screen Titles**: `.title2`, `.bold`
- **Headlines**: `.title3`, `.bold`
- **Body Cards**: 14pt, `lineSpacing(5)`
- **Captions**: `.caption`, secondary color

---

## 🔧 Tech Stack

| Layer | Technology |
|-------|------------|
| **UI** | SwiftUI (iOS 17+) |
| **Architecture** | MVVM |
| **Backend** | Supabase (Auth + PostgreSQL) |
| **News API** | NewsData.io |
| **AI** | Google Gemini 1.5 Flash (REST API) |
| **Speech** | Apple Speech framework (`SFSpeechRecognizer`) |
| **Haptics** | `UIImpactFeedbackGenerator` / `UINotificationFeedbackGenerator` |

---

## 🤖 AI Development Context

This app was developed with AI assistance using an extensive context file (`CLAUDE.md`) that contains:
- Exact color specifications and typography rules
- Screen-by-screen layout specifications
- API integration patterns
- Architecture guidelines and folder structure

The `CLAUDE.md` file is included in the repository as a reference for the AI-assisted development workflow.

---

## 📄 License

This project is for educational/assessment purposes.

---

## 👤 Author

**Harshit Kumar**

Built with ❤️ and AI assistance.
