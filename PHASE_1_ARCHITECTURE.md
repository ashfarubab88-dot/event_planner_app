# PHASE 1: Project Architecture & Planning

## 1. PROJECT OVERVIEW

**Smart Event Planning System** is a Flutter mobile application that leverages AI and Supabase to help users:
- Plan and manage events efficiently
- Get AI-powered suggestions for events
- Organize with role-based access (Admin/User)
- Track event details and timelines

---

## 2. CLEAN ARCHITECTURE OVERVIEW

```
lib/
├── controllers/          # Business logic & event handlers
├── models/              # Data models & classes
├── services/            # Supabase, AI, Auth services
├── screens/             # UI screens
├── widgets/             # Reusable UI components
├── providers/           # State management (Provider)
└── main.dart            # App entry point
```

### Architecture Pattern: MVC + Service Layer
- **Models**: Define data structures
- **Services**: Handle API calls & business operations
- **Controllers**: Manage state & logic
- **Screens/Widgets**: UI layer
- **Providers**: State management

---

## 3. DETAILED FOLDER STRUCTURE

```
event_planner_app/
│
├── lib/
│   ├── main.dart                    # App entry point
│   │
│   ├── models/                      # Data models
│   │   ├── user_model.dart          # User data
│   │   ├── event_model.dart         # Event data
│   │   ├── suggestion_model.dart    # AI suggestions
│   │   └── response_model.dart      # API responses
│   │
│   ├── services/                    # Backend services
│   │   ├── supabase_service.dart    # Supabase operations
│   │   ├── auth_service.dart        # Authentication
│   │   ├── google_sign_in_service.dart  # Google OAuth
│   │   ├── ai_service.dart          # AI API integration
│   │   └── event_service.dart       # Event operations
│   │
│   ├── controllers/                 # Business logic
│   │   ├── auth_controller.dart     # Auth logic
│   │   ├── event_controller.dart    # Event logic
│   │   ├── ai_controller.dart       # AI logic
│   │   └── role_controller.dart     # Role management
│   │
│   ├── providers/                   # State management (Provider)
│   │   ├── auth_provider.dart
│   │   ├── event_provider.dart
│   │   ├── user_provider.dart
│   │   └── ai_provider.dart
│   │
│   ├── screens/                     # UI Screens
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   ├── signup_screen.dart
│   │   │   └── forgot_password_screen.dart
│   │   ├── user/
│   │   │   ├── home_screen.dart
│   │   │   ├── event_list_screen.dart
│   │   │   ├── create_event_screen.dart
│   │   │   ├── event_detail_screen.dart
│   │   │   └── ai_suggestions_screen.dart
│   │   └── admin/
│   │       ├── admin_dashboard_screen.dart
│   │       ├── manage_users_screen.dart
│   │       └── manage_events_screen.dart
│   │
│   ├── widgets/                     # Reusable components
│   │   ├── custom_button.dart
│   │   ├── custom_text_field.dart
│   │   ├── event_card.dart
│   │   ├── loading_widget.dart
│   │   └── error_widget.dart
│   │
│   ├── constants/                   # App constants
│   │   ├── app_colors.dart
│   │   ├── app_strings.dart
│   │   └── app_routes.dart
│   │
│   ├── utils/                       # Utility functions
│   │   ├── validators.dart
│   │   ├── date_formatter.dart
│   │   └── error_handler.dart
│   │
│   └── core/                        # Core app logic
│       └── app_routes.dart          # Route management
│
├── test/                            # Unit & widget tests
│   ├── unit/
│   └── widget/
│
├── pubspec.yaml                     # Dependencies
└── README.md                        # Project documentation
```

---

## 4. DATABASE DESIGN (SUPABASE)

### 4.1 Users Table
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  full_name VARCHAR(255),
  phone_number VARCHAR(20),
  password_hash VARCHAR(255),
  role ENUM ('admin', 'user') DEFAULT 'user',
  google_id VARCHAR(255),
  profile_picture_url TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  is_active BOOLEAN DEFAULT TRUE
);
```

### 4.2 Events Table
```sql
CREATE TABLE events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  event_name VARCHAR(255) NOT NULL,
  event_description TEXT,
  event_type VARCHAR(100),
  start_date TIMESTAMP NOT NULL,
  end_date TIMESTAMP NOT NULL,
  location VARCHAR(500),
  budget DECIMAL(10, 2),
  estimated_guests INTEGER,
  status ENUM ('planned', 'ongoing', 'completed', 'cancelled') DEFAULT 'planned',
  ai_generated_description TEXT,
  ai_suggestions TEXT (JSON),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### 4.3 Tasks Table (for event planning)
```sql
CREATE TABLE event_tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  task_name VARCHAR(255) NOT NULL,
  description TEXT,
  status ENUM ('pending', 'in_progress', 'completed') DEFAULT 'pending',
  due_date TIMESTAMP,
  priority ENUM ('low', 'medium', 'high') DEFAULT 'medium',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### 4.4 AI Suggestions Table
```sql
CREATE TABLE ai_suggestions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  suggestion_type VARCHAR(100),
  suggestion_text TEXT,
  ai_provider VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### 4.5 Event Invitations Table (optional)
```sql
CREATE TABLE event_invitations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  invitee_email VARCHAR(255) NOT NULL,
  status ENUM ('pending', 'accepted', 'declined') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

---

## 5. AUTHENTICATION PLAN

### 5.1 Authentication Flow
```
1. User Opens App
   ↓
2. Check if user is logged in (via Supabase auth token)
   ├─ YES → Go to Home Screen (based on role)
   └─ NO  → Go to Login Screen
   
3. Login Options:
   ├─ Email/Password Login
   ├─ Email/Password Sign Up
   └─ Google Sign-In
   
4. After Successful Login:
   ├─ Store auth token in local storage
   ├─ Fetch user role
   └─ Navigate to appropriate screen (Admin/User)
```

### 5.2 Authentication Methods
1. **Email/Password (Native)**: Supabase built-in auth
2. **Google Sign-In**: OAuth 2.0 via Google
3. **Session Management**: JWT tokens stored locally

### 5.3 Security Measures
- Hash passwords using bcrypt (Supabase handles this)
- Store JWT tokens securely
- Implement refresh token mechanism
- Row-level security (RLS) on all tables

---

## 6. STATE MANAGEMENT PLAN

Using **Provider** package for simplicity:

```dart
// App will have these providers:
- AuthProvider       // Auth state (user, token, role)
- EventProvider      // Events list & operations
- UserProvider       // User profile & settings
- AIProvider         // AI suggestions & features
```

---

## 7. API INTEGRATIONS

### 7.1 Google Sign-In
- OAuth 2.0 authentication
- User info retrieval
- Seamless login experience

### 7.2 AI API (OpenAI/Gemini)
Three main features:
1. **Event Description Generator**: Generate event descriptions
2. **Event Planning Suggestions**: Budget/time/venue suggestions
3. **Event Summary Generator**: Summarize event details & reminders

---

## 8. DEPENDENCIES TO ADD

```yaml
# Authentication
provider: ^6.4.0
google_sign_in: ^6.2.0
supabase_flutter: ^2.5.6

# UI
google_fonts: ^6.2.1
flutter_svg: ^2.0.13

# AI API
dio: ^5.4.0

# Local Storage
shared_preferences: ^2.2.3

# Utilities
intl: ^0.19.0
connectivity_plus: ^5.0.2
```

---

## 9. KEY FEATURES ROADMAP

| Phase | Feature | Details |
|-------|---------|---------|
| 1 | Architecture | Design & planning |
| 2 | Authentication | Login, Signup, Google Sign-In |
| 3 | User Roles | Admin & User role-based access |
| 4 | Event CRUD | Create, Read, Update, Delete events |
| 5 | AI Features | 3 AI-powered features |
| 6 | State Management | Provider implementation |
| 7 | UI/UX | Modern Material 3 design |
| 8 | Documentation | Complete README & deployment |

---

## 10. USER ROLES & PERMISSIONS

### Admin Role
- View all users
- View all events
- Delete/suspend users or events
- System management

### User Role
- Create personal events
- View own events
- Get AI suggestions
- Invite others to events
- Cannot access admin features

---

## 11. NEXT STEPS (Phase 2)

In **Phase 2**, we will:
1. Set up Supabase backend
2. Create tables in PostgreSQL
3. Configure authentication
4. Add dependencies to pubspec.yaml
5. Implement Google Sign-In
6. Build Login/Signup screens

---

**✅ PHASE 1 COMPLETE**

Ready for Phase 2? Let me know!
