//
//  Untitled.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//
# Layman — iOS News App

## What this app does
Layman is a news reader for business, tech, and startups.
It takes complex news and rewrites it in simple everyday language.
Platform: iOS 17+, SwiftUI only, MVVM architecture.

## EXACT Colors — never change these
- Accent orange: #E8593C
- Welcome gradient top: #F5C5A3 (peach)
- Welcome gradient bottom: #E8593C (orange)
- Page/screen background: #FAF7F2 (cream)
- Content card background: #F5EDE0 (warm beige)
- Primary text: #1A1A1A
- Secondary text: #8A8A8A
- Tab bar background: #FFFFFF
- Border/divider: #E0DDD8
- Bot message bubble: #E8593C at 15% opacity

## EXACT Typography
- Logo "Layman": .largeTitle, .bold
- Screen titles: .title2, .bold
- Article headline in detail: .title3, .bold, lineLimit(2)
- Article row headline: .subheadline, .medium, lineLimit(2)
- Content card text: .body, 14pt, lineSpacing(5)
- Captions: .caption, color #8A8A8A
- Buttons: .headline, .semibold

## All 7 Screens Required
1. WelcomeView
2. AuthView
3. HomeView (Articles Screen)
4. ArticleDetailView (Content Screen)
5. ChatView (Ask Layman)
6. SavedView
7. ProfileView

## Screen 1 — WelcomeView EXACT layout
- Full screen LinearGradient: #F5C5A3 top → #E8593C bottom
- "Layman" logo: bold, centered, top 30% of screen
- Slogan block centered in middle:
  "Business," — dark text
  "tech & startups" — dark text
  "made simple" — #E8593C color, italic
- Swipe pill at bottom 15%:
  Pill shape, #E8593C background, white text
  Text: "Swipe to get started →"
  Arrow icon on left inside pill
  DragGesture: when x offset > 100pt → navigate to AuthView
  Spring animation bounce on the arrow

## Screen 2 — AuthView EXACT layout
- Background: #FAF7F2
- "Layman" small logo at top
- Toggle buttons: "Sign Up" / "Login" segmented style
- Email TextField, Password SecureField
- Fields: white bg, cornerRadius 12, border #E0DDD8
- Submit button: full width, #E8593C, white text, cornerRadius 14, height 50
- Error message: red text below button
- Loading: ProgressView shown during API call
- On success: navigate to HomeView
- Session persists across app launches using Supabase session

## Screen 3 — HomeView EXACT layout
HEADER:
- "Layman" .title2 .bold left
- Magnifier search icon right (opens search bar)
- No navigation bar styling — clean

FEATURED CAROUSEL:
- TabView .tabViewStyle(.page(indexDisplayMode: .never))
- Card height: 200pt, full width, cornerRadius 12
- AsyncImage fills entire card
- LinearGradient overlay on card: Color.clear → Color.black.opacity(0.75), bottom 60%
- Headline text on bottom-left of card: white, bold, 13pt, padding 12
- Custom dot indicators below:
  Active: orange filled circle diameter 8
  Inactive: gray filled circle diameter 5
  HStack spacing 6

TODAY'S PICKS:
- HStack header: "Today's Picks" bold 16pt left + "View All" #E8593C 13pt right
- ForEach ArticleRow:
  Height 72pt
  Thumbnail: 60x60pt, cornerRadius 8, left
  Headline: 14pt, lineLimit(2), right of thumbnail
  Horizontal padding 16, vertical padding 8

BOTTOM TAB BAR:
- TabView with 3 tabs
- Active tint: #E8593C
- Icons: house.fill / bookmark.fill / person.fill
- Labels: Home / Saved / Profile

## Screen 4 — ArticleDetailView EXACT layout
TOP BAR (not NavigationBar — custom HStack):
- chevron.left icon → dismiss, left side
- Spacer
- Right side 3 icons with spacing 20pt:
  1. link (opens WebView sheet)
  2. bookmark or bookmark.fill (toggle saved)
  3. square.and.arrow.up (ShareLink)

HEADLINE:
- .title3 .bold, lineLimit(2), padding horizontal 16, top 12

IMAGE:
- AsyncImage full width, height 180pt, no corner radius (edge to edge)

CONTENT CARDS:
- TabView .tabViewStyle(.page(indexDisplayMode: .never))
- 3 cards total, each ContentCard:
  Background: #F5EDE0, cornerRadius 16, padding 16
  Font: 14pt regular, lineSpacing 5
  Fixed height so exactly 6 lines show
  28-35 words, 2 sentences
- Dot indicators: HStack below TabView
  Active: orange Capsule 12x6pt
  Inactive: gray Circle 6pt

ASK LAYMAN BUTTON:
- .safeAreaInset(edge: .bottom)
- Horizontal padding 16, height 50, cornerRadius 25
- Background: #E8593C
- Label: "✦ Ask Layman" white .headline .semibold
- Tapping opens ChatView as .sheet

WEBVIEW MODAL:
- .sheet presenting SafariView using SFSafariViewController
- Never open Safari app externally

## Screen 5 — ChatView EXACT layout
HEADER:
- "Ask Layman" title centered
- X close button right

MESSAGES LIST:
- ScrollView with LazyVStack
- Bot message: left aligned
  Small orange circle avatar "L" left of bubble
  Bubble: #E8593C at 15% opacity, cornerRadius 16, corners(topLeft=4)
  Text: #1A1A1A
- User message: right aligned
  Bubble: #E8593C solid, white text, cornerRadius 16

ON OPEN:
- Show initial bot message: "Hi, I'm Layman! What can I answer for you?"
- Call Gemini to generate 3 question suggestions about the article
- Show 3 orange pill chips below initial message
- Tapping chip sends it as a message

INPUT BAR (.safeAreaInset bottom):
- White pill TextField, border #E0DDD8, cornerRadius 24
- Placeholder: "Type your question..."
- mic.fill icon left (non-functional)
- Orange circle send button right with arrow.up icon
- On send: call Gemini with article context + question
- AI response: max 2 sentences, simple language

GEMINI SYSTEM PROMPT to use:
"You are Layman, a friendly news assistant. The user is reading this article: [title + summary]. 
Answer questions in 1-2 sentences max. Use very simple everyday language. No jargon."

## Screen 6 — SavedView EXACT layout
- Header: "Saved" .title2 .bold left + magnifier icon right
- Same ArticleRow as HomeView
- Fetch from Supabase saved_articles where user_id = current user
- Swipe to delete row → removes from Supabase
- Empty state: centered text "Nothing saved yet"
- Search bar filters by headline

## Screen 7 — ProfileView EXACT layout
- Circle avatar with user initials
- Email text
- "Member since" date
- Saved articles count badge
- Sign Out button: red, calls supabase.auth.signOut()
- On sign out: go back to WelcomeView

## Folder structure
Layman/
  Models/
    Article.swift
    ChatMessage.swift
  Services/
    SupabaseService.swift
    NewsService.swift
    GeminiService.swift
  ViewModels/
    AuthViewModel.swift
    HomeViewModel.swift
    ArticleViewModel.swift
    ChatViewModel.swift
    SavedViewModel.swift
  Views/
    Welcome/WelcomeView.swift
    Auth/AuthView.swift
    Home/HomeView.swift
    Home/FeaturedCarousel.swift
    Home/ArticleRow.swift
    Article/ArticleDetailView.swift
    Article/ContentCard.swift
    Article/SafariView.swift
    Chat/ChatView.swift
    Saved/SavedView.swift
    Profile/ProfileView.swift
  Config/
    AppTheme.swift
    Secrets.xcconfig

## API Keys — stored in Secrets.xcconfig (gitignored)
SUPABASE_URL = paste_your_url
SUPABASE_ANON_KEY = paste_your_key
NEWSDATA_API_KEY = paste_your_key
GEMINI_API_KEY = paste_your_key

## Headline rules (ENFORCED in NewsService)
- Max 52 characters
- Casual conversational tone
- Rewrite formal headlines to casual

## Content card rules (ENFORCED in NewsService)
- Split article into 3 parts
- Each part: exactly 2 sentences, 28-35 words
- Simple language, no jargon

## Architecture rules
- All ViewModels: @MainActor class, ObservableObject
- All network calls: async/await
- Never hardcode API keys in Swift files
- Use @StateObject in Views, @EnvironmentObject for shared state
```

---

# PART 2 — Open Antigravity and Start Building

## How Antigravity works
- It's an AI coding assistant — you type prompts, it writes code
- It can read your files if you drag them into the chat or open the project folder
- Always start each new Antigravity session by dragging your `CLAUDE.md` file into the chat first

---

## PROMPT 1 — Project scaffold (copy-paste exactly)
```
Read the CLAUDE.md file I attached.

Create the complete folder structure for the Layman iOS SwiftUI app exactly as described in CLAUDE.md.

Also do these things:
1. Create Secrets.xcconfig in the Config folder with these placeholder lines:
   SUPABASE_URL = your_url_here
   SUPABASE_ANON_KEY = your_key_here
   NEWSDATA_API_KEY = your_key_here
   GEMINI_API_KEY = your_key_here

2. Create AppTheme.swift with:
   - All colors from CLAUDE.md as static Color extensions
   - A Color(hex:) initializer extension
   - The gradient defined as a static LinearGradient

3. Create Article.swift model with fields:
   id, title, laymanTitle, description, laymanSummary (array of 3 strings),
   imageURL, sourceURL, publishedAt. Make it Codable and Identifiable.

4. Create ChatMessage.swift with: id, text, isUser, timestamp. Identifiable.

5. Create Config.swift that safely reads all 4 keys from Bundle Info.plist.
   Show me how to link Secrets.xcconfig to the Xcode target.

Do not write any View code yet. Just structure and models.
```

---

## PROMPT 2 — Supabase setup (copy-paste exactly)
```
Read CLAUDE.md. Now build the complete Supabase integration.

1. Add Supabase Swift SDK via Swift Package Manager:
   URL: https://github.com/supabase/supabase-swift
   Version: latest stable

2. Build SupabaseService.swift as a singleton (@MainActor):
   - Initialize Supabase client using URL and anon key from Config.swift
   - func signUp(email: String, password: String) async throws
   - func signIn(email: String, password: String) async throws
   - func signOut() async throws
   - var currentUser: User? — reads from supabase.auth.currentUser
   - func saveArticle(_ article: Article) async throws — inserts to saved_articles
   - func unsaveArticle(articleId: String) async throws — deletes from saved_articles
   - func fetchSavedArticles() async throws -> [Article]
   - func isArticleSaved(articleId: String) async throws -> Bool
   - Session automatically persists using Supabase built-in session management

3. Build AuthViewModel.swift:
   - @Published var isLoggedIn: Bool
   - @Published var errorMessage: String
   - @Published var isLoading: Bool
   - func signUp(email:password:) async
   - func signIn(email:password:) async
   - func signOut() async
   - Check session on init — if session exists set isLoggedIn = true

Show me the exact Package.swift or SPM steps in Xcode too.
```

---

## PROMPT 3 — Welcome + Auth screens (copy-paste exactly)
```
Read CLAUDE.md. Build WelcomeView.swift and AuthView.swift exactly matching the design spec.

WELCOMEVIEW:
- Full screen ZStack
- Background: LinearGradient from AppTheme, ignoresSafeArea
- Top section: "Layman" text, .largeTitle, .bold, centered
- Middle section: VStack with "Business," then "tech & startups" in dark,
  then "made simple" in #E8593C italic
- Bottom section: SwipeButton component
  Pill shape, #E8593C background, white "Swipe to get started →" text
  Left side has a chevron.right or arrow icon
  DragGesture on the pill: when translation.width > 100 → set showAuth = true
  Use @State var dragOffset: CGFloat = 0 for animation
  The pill moves slightly right as user drags
  withAnimation(.spring()) when navigating
- NavigationLink to AuthView triggered by showAuth

AUTHVIEW:
- Background: #FAF7F2 ignoresSafeArea
- "Layman" small title at top
- Picker for "Login" / "Sign Up" segmented style
- Email TextField with email keyboard
- Password SecureField
- All fields: white bg, cornerRadius 12, overlay border #E0DDD8, padding 14, height 50
- Submit Button: full width, #E8593C, white text, height 50, cornerRadius 14
- Error Text: red, .caption, shows authViewModel.errorMessage
- ProgressView overlay when isLoading
- On success: navigate to HomeView using @EnvironmentObject AuthViewModel
- Use AuthViewModel from CLAUDE.md

Make both views pixel perfect to the design in CLAUDE.md.
No placeholder colors — use exact hex values.
```

---

## PROMPT 4 — News API service (copy-paste exactly)
```
Read CLAUDE.md. Build NewsService.swift.

1. Fetch from NewsData.io:
   URL: https://newsdata.io/api/1/news
   Parameters: apikey=KEY, category=business,technology, language=en, size=10

2. Parse the JSON response into [Article]. The API returns:
   { results: [ { article_id, title, description, image_url, link, pubDate } ] }

3. After fetching, for each article:
   a. Rewrite the title to be casual and max 52 chars — use this logic:
      If title > 52 chars, truncate at last word before 52 chars and add "..."
      Make it sound conversational (replace formal words: "announces"→"just dropped",
      "raises"→"raised", "launches"→"just launched")
   
   b. Split the description into exactly 3 laymanSummary parts:
      Split by sentences. Group into 3 roughly equal groups.
      Each group must be 28-35 words. If too long, trim. If too short, combine sentences.
      Store as array of 3 strings in laymanSummary.

4. Handle missing images — use a placeholder color if imageURL is nil.

5. Build HomeViewModel.swift:
   - @Published var featuredArticles: [Article] — first 5
   - @Published var todaysPicks: [Article] — rest
   - @Published var isLoading: Bool
   - @Published var errorMessage: String
   - @Published var searchText: String
   - var filteredPicks: [Article] — filters todaysPicks by searchText
   - func fetchArticles() async — calls NewsService
   - Call fetchArticles() on init

Show me the exact Codable structs for the NewsData.io response too.
```

---

## PROMPT 5 — Home screen (copy-paste exactly)
```
Read CLAUDE.md. Build HomeView.swift, FeaturedCarousel.swift, and ArticleRow.swift.

HOMEVIEW:
- NavigationView wrapping a ScrollView
- Custom navigation header (not default nav bar):
  HStack: "Layman" .title2 .bold left, Spacer, magnifier Button right
  When search icon tapped: show SearchBar below header
- FeaturedCarousel component
- "Today's Picks" section:
  HStack header: "Today's Picks" .headline .bold left + "View All" #E8593C right
  ForEach homeViewModel.filteredPicks: ArticleRow
  Each row taps to push ArticleDetailView
- Background: #FAF7F2

FEATUREDCAROUSEL:
- Takes [Article] as input
- TabView with .tabViewStyle(.page(indexDisplayMode: .never))
- .frame(height: 200)
- Each card: ZStack
  AsyncImage filling full card with .fill contentMode, cornerRadius 12
  LinearGradient overlay: clear → black 0.75, bottom 60% of card
  VStack bottom-left: article.laymanTitle text, white, .subheadline .bold, padding 12
- Custom dot indicators in HStack below TabView:
  ForEach index: if active Circle 8pt orange, else Circle 5pt gray

ARTICLEROW:
- HStack height 72
- AsyncImage 60x60 cornerRadius 8
- VStack left aligned: laymanTitle .subheadline .medium lineLimit(2),
  source name .caption #8A8A8A
- Padding horizontal 16, vertical 8
- NavigationLink to ArticleDetailView

TAB BAR in ContentView.swift:
- TabView with .accentColor(Color(hex:"E8593C"))
- Tab 1: HomeView, label Home, icon house.fill
- Tab 2: SavedView, label Saved, icon bookmark.fill
- Tab 3: ProfileView, label Profile, icon person.fill
- Only show if authViewModel.isLoggedIn

Build all three files. Use exact colors from CLAUDE.md.
```

---

## PROMPT 6 — Article detail screen (copy-paste exactly)
```
Read CLAUDE.md. Build ArticleDetailView.swift, ContentCard.swift, and SafariView.swift.

ARTICLEDETAILVIEW takes one Article as input.

LAYOUT (ScrollView with VStack, plus fixed bottom button):

1. Custom top bar (HStack, padding 16):
   - Button with chevron.left → dismiss
   - Spacer
   - HStack spacing 20:
     Button link icon → set showSafari = true
     Button bookmark/bookmark.fill → toggle saved in Supabase
     ShareLink with article.sourceURL

2. Headline:
   Text(article.laymanTitle), .title3, .bold, lineLimit(2)
   Padding horizontal 16, top 12

3. Article image:
   AsyncImage full width, frame height 180, clipped
   No corner radius — edge to edge

4. Content cards section:
   @State var currentCard = 0
   TabView(selection: $currentCard):
     ForEach 0..<3: ContentCard(text: article.laymanSummary[index])
       .tag(index)
   .tabViewStyle(.page(indexDisplayMode: .never))
   .frame(height: 200)
   
   Below TabView: HStack dots
     ForEach 0..<3: if i==currentCard: Capsule 12x6 orange else Circle 6 gray

5. Fixed bottom button using .safeAreaInset(edge: .bottom):
   Button "✦ Ask Layman"
   Full width minus 32 padding, height 50, cornerRadius 25, #E8593C bg
   Tapping: showChat = true

CONTENTCARD:
- Takes String text
- ZStack: RoundedRectangle fill #F5EDE0 cornerRadius 16
- Text(text), 14pt, lineSpacing(5), padding 16
- Fixed frame height 192 (6 lines at 14pt with lineSpacing 5)

SAFARIVIEW (UIViewControllerRepresentable):
- Wraps SFSafariViewController
- Opens article.sourceURL
- Presented as .sheet(isPresented: $showSafari)

ARTICLEVIEWMODEL:
- @Published var isSaved: Bool
- func toggleSave(article:) async — calls SupabaseService
- Check isSaved on appear

Build all files. Make it pixel perfect to CLAUDE.md spec.
```

---

## PROMPT 7 — Gemini AI + Chat screen (copy-paste exactly)
```
Read CLAUDE.md. Build GeminiService.swift and ChatView.swift.

GEMINISERVICE:
Use Gemini 1.5 Flash REST API (free tier).
Endpoint: https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=KEY

func ask(question: String, articleContext: String) async throws -> String:
  Build request body:
  {
    "system_instruction": { "parts": [{"text": "You are Layman, a friendly news assistant. Answer in 1-2 sentences max. Use very simple everyday language. No jargon. Be conversational."}] },
    "contents": [{"parts": [{"text": "Article context: [articleContext]\n\nQuestion: [question]"}]}]
  }
  Parse response: data.candidates[0].content.parts[0].text
  Return the text string

func generateSuggestions(articleContext: String) async throws -> [String]:
  Prompt: "Given this article: [articleContext], generate exactly 3 short curiosity questions a reader might ask. Return only a JSON array of 3 strings, nothing else."
  Parse JSON array from response
  Return [String] with 3 questions

CHATVIEWMODEL:
- Takes Article on init
- @Published var messages: [ChatMessage]
- @Published var suggestions: [String]
- @Published var inputText: String
- @Published var isLoading: Bool
- var articleContext: String — combines article title + all 3 summary parts
- func onAppear() async:
    Add initial bot message "Hi, I'm Layman! What can I answer for you?"
    Call generateSuggestions → set suggestions
- func sendMessage(_ text: String) async:
    Add user ChatMessage
    Set isLoading true
    Call GeminiService.ask(question: text, articleContext: articleContext)
    Add bot ChatMessage with response
    Set isLoading false

CHATVIEW (presented as .sheet):
- VStack:
  1. Header HStack: "Ask Layman" .headline center, X button right → dismiss
  2. ScrollView LazyVStack:
     ForEach messages: MessageBubble(message:)
     If suggestions not empty and messages.count == 1:
       Text "Question Suggestions" .caption gray
       ForEach suggestions: Button orange pill chip → sendMessage(suggestion)
  3. .safeAreaInset bottom: input bar HStack:
     Image(systemName:"mic.fill") gray
     TextField "Type your question..." bound to inputText
     Button orange circle arrow.up icon → sendMessage(inputText)

MESSAGEBUBBLE component:
- if message.isUser:
    HStack Spacer + bubble: #E8593C bg, white text, cornerRadius 16, max width 280
- else:
    HStack: Circle "L" orange 28pt avatar + bubble: #E8593C 15% opacity bg, dark text, cornerRadius 16, max width 280 + Spacer
- Animate each bubble appearing: .transition(.move(edge:.bottom).combined(with:.opacity))

Build all files. The chat must use real Gemini API — no mocked responses.
```

---

## PROMPT 8 — Saved + Profile screens (copy-paste exactly)
```
Read CLAUDE.md. Build SavedView.swift, SavedViewModel.swift, and ProfileView.swift.

SAVEDVIEWMODEL:
- @Published var savedArticles: [Article]
- @Published var searchText: String
- @Published var isLoading: Bool
- var filteredArticles: [Article] — filters by searchText on title
- func fetchSaved() async — calls SupabaseService.fetchSavedArticles()
- func deleteArticle(_ article: Article) async — calls SupabaseService.unsaveArticle()
- Call fetchSaved() on init

SAVEDVIEW:
- NavigationView
- Custom header HStack: "Saved" .title2 .bold left, magnifier icon right
- SearchBar below header (shows when search tapped)
- List or LazyVStack of ArticleRow (same component as HomeView)
  .swipeActions: delete button → savedViewModel.deleteArticle()
- Empty state if savedArticles.isEmpty:
  VStack center: bookmark icon large gray, Text "Nothing saved yet" gray
- .onAppear: fetchSaved()
- Background: #FAF7F2

PROFILEVIEW:
- VStack centered, padding 32
- Circle avatar 80pt diameter:
  Background: #E8593C
  Text: first letter of email, white, .title, .bold
- Text(email): .headline, padding top 12
- Text("Member since " + formatted date): .caption, gray
- HStack: bookmark icon + Text("\(savedCount) articles saved"): .subheadline
- Divider with padding 24
- Button "Sign Out":
  Text color: red, .headline
  Action: authViewModel.signOut() → navigate back to WelcomeView
- Background: #FAF7F2 ignoresSafeArea

Make both views complete and functional.
```

---

## PROMPT 9 — Wire everything together (copy-paste exactly)
```
Read CLAUDE.md. Now wire the entire app together in ContentView.swift and LaymanApp.swift.

LAYMANAPP.swift:
- Create SupabaseService singleton
- Create AuthViewModel as @StateObject
- Inject as @EnvironmentObject into ContentView

CONTENTVIEW.swift:
- Check authViewModel.isLoggedIn
- If false: WelcomeView (full screen, no tab bar)
- If true: MainTabView with 3 tabs

MAINTABVIEW:
- TabView .accentColor(Color(hex: "E8593C"))
- Tab 1: NavigationView { HomeView() } icon house.fill label "Home"
- Tab 2: NavigationView { SavedView() } icon bookmark.fill label "Saved"
- Tab 3: NavigationView { ProfileView() } icon person.fill label "Profile"

NAVIGATION FLOW:
- WelcomeView → (swipe) → AuthView → (login success) → MainTabView
- HomeView article row tap → ArticleDetailView (pushed)
- ArticleDetailView "Ask Layman" button → ChatView (sheet)
- ArticleDetailView link icon → SafariView (sheet)
- ProfileView sign out → WelcomeView (reset navigation stack)

Also make sure:
- @EnvironmentObject AuthViewModel is passed everywhere needed
- ArticleDetailView receives Article via init parameter
- ChatView receives Article via init parameter
- App works on iPhone 14 Pro (390pt width)
- No crashes on empty states

Fix any compilation errors and make sure the app builds and runs.
```

---

## PROMPT 10 — Final polish (copy-paste exactly)
```
Read CLAUDE.md. Polish the complete app. Apply all these improvements:

1. WelcomeView: add .scaleEffect spring animation to "Layman" logo on appear

2. FeaturedCarousel: auto-scroll every 4 seconds using Timer

3. ArticleRow: .scaleEffect(0.97) press animation on tap

4. Content cards: .animation(.spring(response:0.4, dampingFraction:0.8))

5. Bookmark icon in ArticleDetailView: when toggled, animate .scaleEffect 1.3 → 1.0 with spring

6. Chat messages: each new message .transition(.asymmetric(insertion: .move(edge:.bottom).combined(with:.opacity), removal: .opacity))

7. All AsyncImage: add .redacted(.placeholder) shimmer while loading

8. Ask Layman button: subtle pulse animation using .scaleEffect repeating 1.0→1.03

9. Make sure search works on both HomeView and SavedView

10. Make sure bookmark syncs correctly — when user saves in ArticleDetailView, it appears in SavedView immediately

11. Test and fix these edge cases:
    - No internet connection: show error message
    - Article has no image: show gray placeholder
    - Gemini API fails: show "Sorry, try again" message in chat
    - Empty news results: show friendly message

12. Run on iPhone 14 Pro simulator and fix any layout issues.
    Make sure nothing is cut off and all safe areas are respected.
