# ShopEase — Flutter E-Commerce App

git

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Screenshots Flow](#screenshots-flow)
- [Dependencies](#dependencies)
- [Getting Started](#getting-started)
- [Firebase Setup](#firebase-setup)
- [Firestore Data Migration](#firestore-data-migration)
- [Exercises Covered](#exercises-covered)
- [Responsive Design](#responsive-design)
- [Offline Support](#offline-support)

---

## Overview

ShopEase is a production-style e-commerce app that demonstrates best practices in Flutter development including clean architecture, reactive state management, responsive UI, Firebase integration, and offline-first design. The app fetches product data from the FakeStore API, caches it locally, migrates it to Firestore, and provides real-time updates through Firestore snapshots. User authentication is handled via Firebase Auth with email/password, and each user's favorites are stored in a per-user Firestore subcollection.

---

## Features

### Authentication
- **Sign Up** with email and password (Firebase Auth)
- **Sign In** with email and password
- **Sign Out** with confirmation dialog
- **Auto-login** — if user is already authenticated, skip login screen
- **StreamBuilder** pattern via `AuthProvider` listening to `authStateChanges`
- **Splash Screen** — displayed while Firebase checks auth state
- **Error mapping** — Firebase error codes translated to user-friendly messages

### Product Browsing
- **Home Screen** — grid of all products with SliverAppBar
- **Category Filter** — modern FilterChips to filter by category
- **Categories Screen** — dedicated screen with filter bar + product grid
- **Product Cards** — modern card design with image, title, price, category badge
- **Real-time data** — products stream from Firestore `snapshots()`

### Shopping Cart
- **Add to Cart** from any product card or favorites screen
- **Quantity Management** — increment/decrement per item
- **Remove Items** — delete individual items from cart
- **Clear Cart** — remove all items with confirmation dialog
- **Total Calculation** — automatic subtotal and grand total
- **Checkout Dialog** — animated order confirmation

### Favorites
- **Toggle Favorite** — heart icon on any product card
- **Per-User Storage** — favorites stored at `users/{userId}/favorites` in Firestore
- **Real-time Sync** — Firestore `snapshots()` keeps favorites in sync across devices
- **Optimistic UI** — instant heart toggle, reverts on failure
- **Local Backup** — also saved to SharedPreferences for offline access

### Data & Connectivity
- **Firestore as Primary Source** — real-time product data from `products` collection
- **Auto-Migration** — if Firestore is empty, automatically fetches from API and uploads
- **Manual Migration** — cloud upload button in AppBar to re-migrate on demand
- **API Fallback** — if Firestore fails, falls back to FakeStore API
- **Local Cache** — if API also fails, loads from file cache via `path_provider`
- **Offline Banner** — amber banner when showing cached data

### Responsive Design
- **Phone Layout** — bottom TabBar navigation
- **Tablet Layout** — left NavigationRail navigation (width >= 600)
- **Breakpoints**:
  - `< 360px` — small phone
  - `360–599px` — medium phone
  - `600–899px` — tablet
  - `900px+` — large tablet / desktop
- **Adaptive Grid** — cross-axis count and aspect ratio adjust per screen size
- **Responsive Typography** — font sizes scale with screen width

---

## Architecture

The app follows a **clean layered architecture** with clear separation of concerns:

```
┌─────────────────────────────────────────────────┐
│                    SCREENS                       │
│  (SplashScreen, LoginScreen, RegisterScreen,     │
│   HomeScreen, CategoriesScreen, CartScreen,       │
│   FavoritesScreen)                                │
├─────────────────────────────────────────────────┤
│                   WIDGETS                        │
│  (ProductCard, AuthTextField, CategoryFilterBar,  │
│   LoadingWidget, OfflineBanner, EmptyStateWidget) │
├─────────────────────────────────────────────────┤
│                  PROVIDERS                       │
│  (AuthProvider, ProductProvider, CartProvider,     │
│   FavoritesProvider, CategoryProvider)             │
├─────────────────────────────────────────────────┤
│                  SERVICES                        │
│  (FirebaseAuthService, FirestoreService,           │
│   MigrationService, ApiService,                    │
│   LocalStorageService, CacheService)               │
├─────────────────────────────────────────────────┤
│                   MODELS                         │
│  (ProductModel, UserModel, CartItem,               │
│   FavoriteItem)                                    │
└─────────────────────────────────────────────────┘
```

**Data Flow:**
```
Screens → Providers → Services → External (Firebase / API / Cache)
   ↑           |
   └─── notifyListeners() ───┘
```

---

## Project Structure

```
lib/
├── main.dart                          # App entry, Firebase init, AuthWrapper
├── firebase_options.dart              # Placeholder (replace after flutterfire configure)
│
├── models/
│   ├── product_model.dart             # Product with fromJson/toJson + fromDoc/toMap
│   ├── user_model.dart                # User with fromFirebaseUser factory
│   ├── cart_item.dart                 # Cart item with product + quantity + subtotal
│   └── favorite_item.dart             # Favorite with fromJson/toJson + fromDoc/toMap
│
├── services/
│   ├── firebase_auth_service.dart     # FirebaseAuth wrapper (signUp, signIn, signOut, stream)
│   ├── firestore_service.dart         # Firestore CRUD + batch upload + real-time streams
│   ├── migration_service.dart         # One-time API → Firestore migration helper
│   ├── api_service.dart               # FakeStore API HTTP client
│   ├── local_storage_service.dart     # SharedPreferences favorites persistence
│   └── cache_service.dart             # File-based product cache via path_provider
│
├── providers/
│   ├── auth_provider.dart             # Auth state, Firebase Auth listener, error mapping
│   ├── product_provider.dart          # Products from Firestore stream + auto-migration
│   ├── cart_provider.dart             # Cart items, quantities, total calculation
│   ├── favorites_provider.dart        # Per-user Firestore favorites + local fallback
│   └── category_provider.dart         # Selected category filter state
│
├── screens/
│   ├── splash_screen.dart             # Branded loading screen while checking auth
│   ├── login_screen.dart              # Email/password sign in form
│   ├── register_screen.dart           # Email/password/confirm sign up form
│   ├── home_screen.dart               # Product grid + migration button + logout
│   ├── categories_screen.dart         # Category filter chips + filtered product grid
│   ├── cart_screen.dart               # Cart items + quantity controls + checkout
│   └── favorites_screen.dart          # Favorited products list with actions
│
└── widgets/
    ├── product_card.dart              # Modern product card with image, details, actions
    ├── auth_text_field.dart           # Reusable styled TextFormField for auth screens
    ├── category_filter_bar.dart       # Horizontal FilterChip list
    ├── loading_widget.dart            # Centered CircularProgressIndicator + message
    ├── offline_banner.dart            # Amber "You are offline" banner
    └── empty_state_widget.dart        # Reusable empty state with icon, title, subtitle
```

---

## Screenshots Flow

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│  Splash       │────→│  Login       │────→│  Home        │
│  Screen       │     │  Screen      │     │  Screen      │
│              │     │              │     │  (Product     │
│  (Checking    │     │  (Email +    │     │   Grid +     │
│   Auth State) │     │   Password)  │     │   Categories)│
└──────────────┘     └──────────────┘     └──────────────┘
                          │                      │
                          ↓                      ↓
                     ┌──────────────┐     ┌──────────────┐
                     │  Register    │     │  Categories  │
                     │  Screen      │     │  Screen      │
                     │              │     │  (Filter     │
                     │  (Create     │     │   Chips +    │
                     │   Account)   │     │   Grid)      │
                     └──────────────┘     └──────────────┘
                                               │
                          ┌────────────────────┼────────────────────┐
                          ↓                    ↓                    ↓
                     ┌──────────┐       ┌──────────┐        ┌──────────┐
                     │  Cart    │       │Favorites │        │  Logout  │
                     │  Screen  │       │  Screen  │        │  Dialog  │
                     └──────────┘       └──────────┘        └──────────┘
```

---

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `provider` | ^6.1.2 | State management with ChangeNotifier |
| `firebase_core` | ^3.13.0 | Firebase initialization |
| `firebase_auth` | ^5.5.3 | Email/password authentication |
| `cloud_firestore` | ^5.6.7 | Real-time database with snapshots |
| `http` | ^1.2.2 | HTTP client for FakeStore API |
| `shared_preferences` | ^2.3.4 | Local key-value storage for favorites backup |
| `path_provider` | ^2.1.5 | File system access for product cache |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |

---

## Getting Started

### Prerequisites

- Flutter SDK >= 3.11.5
- Dart >= 3.11.5
- A Firebase project (see [Firebase Setup](#firebase-setup))
- Android Studio / VS Code with Flutter extension

### Installation

```bash
# 1. Clone the repository
git clone <your-repo-url>
cd ecommerce_app

# 2. Install dependencies
flutter pub get

# 3. Set up Firebase (see Firebase Setup section below)
flutterfire configure

# 4. Replace lib/firebase_options.dart with the generated file

# 5. Run the app
flutter run
```

---

## Firebase Setup

### Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add Project"** and follow the setup wizard
3. Enable **Authentication** → **Email/Password** sign-in method
4. Enable **Cloud Firestore** → Start in **test mode** (for development)

### Step 2: Install FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
```

### Step 3: Configure Firebase for Your App

```bash
flutterfire configure
```

This command will:
- Create a new Firebase app (or select an existing one)
- Register your Android/iOS/Web platforms
- Generate `firebase_options.dart` with your project credentials

### Step 4: Replace the Placeholder

Replace `lib/firebase_options.dart` with the generated file from `flutterfire configure`.

### Step 5: Firestore Indexes

No custom composite indexes are required for this app. All queries use simple collection reads.

### Firestore Security Rules (Development)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Products — read-only for all, write for authenticated users
    match /products/{productId} {
      allow read: if true;
      allow write: if request.auth != null;
    }

    // Per-user favorites — only the owner can read/write
    match /users/{userId}/favorites/{favoriteId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

---

## Firestore Data Migration

The app includes an automatic data migration system that moves products from the FakeStore API into Firestore.

### How It Works

```
App Starts → ProductProvider.initialize()
  │
  ├─ Listen to Firestore "products" collection (real-time stream)
  │
  └─ Check: Is Firestore "products" collection empty?
       │
       ├─ YES → Auto-migration triggers:
       │         1. Fetch 20 products from FakeStore API
       │         2. Cache products locally (file cache)
       │         3. Delete any existing Firestore products
       │         4. Batch upload all products to Firestore
       │         5. Stream auto-picks up new data → UI updates
       │
       └─ NO  → Stream already providing data → done
```

### Manual Migration

Tap the **cloud upload** icon in the Home screen AppBar:
1. Confirmation dialog appears
2. Fetches fresh data from FakeStore API
3. Replaces all Firestore products with new batch
4. Migration banner shows progress / success / error

### Firestore Document Structure

Each product is stored at `products/product_{id}`:

```json
{
  "id": 1,
  "title": "Fjallraven - Foldsack No. 1 Backpack",
  "price": 109.95,
  "description": "Your perfect pack for everyday use...",
  "category": "men's clothing",
  "image": "https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg"
}
```

Each user's favorites are stored at `users/{userId}/favorites/{productId}`:

```json
{
  "productId": 1,
  "title": "Fjallraven - Foldsack No. 1 Backpack",
  "price": 109.95,
  "description": "Your perfect pack for everyday use...",
  "category": "men's clothing",
  "image": "https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg"
}
```

---

## Exercises Covered

### Exercise 1: Firebase Authentication

| Requirement | Implementation |
|-------------|---------------|
| Firebase Auth Email/Password sign up | `FirebaseAuthService.signUp()` + `RegisterScreen` |
| Firebase Auth Email/Password sign in | `FirebaseAuthService.signIn()` + `LoginScreen` |
| StreamBuilder for auth state | `AuthProvider` listens to `authStateChanges` |
| Conditional screen display | `AuthWrapper` switches between Splash / Login / Main App |
| Sign out | `AuthProvider.signOut()` + confirmation dialog in HomeScreen |
| Error handling | `_mapFirebaseError()` translates Firebase error codes |

**Files:** `firebase_auth_service.dart`, `auth_provider.dart`, `user_model.dart`, `splash_screen.dart`, `login_screen.dart`, `register_screen.dart`, `auth_text_field.dart`

### Exercise 2: Firestore Products Collection

| Requirement | Implementation |
|-------------|---------------|
| Products in Firestore "products" collection | `FirestoreService.getProductsStream()` |
| Real-time snapshots | `_firestoreService.getProductsStream().listen()` in ProductProvider |
| fromDoc / toMap model methods | `ProductModel.fromDoc()`, `ProductModel.toMap()` |
| Auto-migration from API | `MigrationService.migrateProductsToFirestore()` |
| Batch upload | `FirestoreService.batchUploadProducts()` with WriteBatch |

**Files:** `firestore_service.dart`, `migration_service.dart`, `product_provider.dart`, `product_model.dart`

### Exercise 3: Per-User Favorites in Firestore

| Requirement | Implementation |
|-------------|---------------|
| Path: `users/{userId}/favorites` | `FirestoreService._favoritesRef(userId)` |
| set() for adding favorites | `FirestoreService.addFavorite()` using `.set()` |
| update() for updating favorites | `FirestoreService.updateFavorite()` using `.update()` |
| delete() for removing favorites | `FirestoreService.removeFavorite()` using `.delete()` |
| snapshots() for real-time sync | `FirestoreService.getFavoritesStream()` using `.snapshots()` |
| Optimistic UI updates | `FavoritesProvider.toggleFavorite()` with revert on failure |

**Files:** `firestore_service.dart`, `favorites_provider.dart`, `favorite_item.dart`

---

## Responsive Design

The app adapts its layout based on screen dimensions using `MediaQuery`:

### Navigation

| Screen Width | Navigation Style |
|-------------|-----------------|
| < 600px | Bottom TabBar |
| >= 600px | Left NavigationRail |

### Product Grid

| Screen Width | Columns | Aspect Ratio |
|-------------|---------|-------------|
| < 360px | 1 | 0.72 |
| 360–599px | 2 | 0.60 |
| 600–899px | 3 | 0.56 |
| 900–1199px | 4 | 0.52 |
| >= 1200px | 5 | 0.52 |

### Typography Scaling

All font sizes, paddings, icon sizes, and card radii are calculated dynamically based on `MediaQuery.of(context).size` using ternary breakpoints for small / medium / large screens.

---

## Offline Support

The app implements a three-tier fallback system:

```
1. Firestore (primary — real-time)
   ↓ Failed?
2. FakeStore API (secondary — live HTTP)
   ↓ Failed?
3. Local File Cache (tertiary — offline)
   ↓ No cache?
4. Error state with message
```

When running in offline mode, an **amber banner** appears at the top of the Home screen informing the user that cached data is being displayed. Favorites are also backed up to `SharedPreferences` so they remain available when the device is offline.

---

## License

This project is for educational purposes. Feel free to use and modify it.
