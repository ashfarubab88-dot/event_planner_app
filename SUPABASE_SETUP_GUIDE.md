# SUPABASE SETUP INSTRUCTIONS - PHASE 2

## 🔑 Current Supabase Configuration

Your app already has Supabase connected with:
- **URL**: `https://lkjxxhvnhsjixxvhfidw.supabase.co`
- **Anon Key**: Already configured in main.dart (Phase 1)

---

## ✅ NEXT STEPS: Setup Database Tables

### Step 1: Go to Supabase Console
1. Visit [supabase.com](https://supabase.com)
2. Login to your account
3. Select your project

### Step 2: Create Tables Using SQL

Open the **SQL Editor** in Supabase and execute the following SQL commands:

#### 2.1 Create USERS Table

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

-- Create index on email for faster queries
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_google_id ON users(google_id);
```

#### 2.2 Create EVENTS Table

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
  ai_suggestions TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for faster queries
CREATE INDEX idx_events_user_id ON events(user_id);
CREATE INDEX idx_events_start_date ON events(start_date);
```

#### 2.3 Create EVENT_TASKS Table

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

-- Create index
CREATE INDEX idx_event_tasks_event_id ON event_tasks(event_id);
```

#### 2.4 Create AI_SUGGESTIONS Table

```sql
CREATE TABLE ai_suggestions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  suggestion_type VARCHAR(100),
  suggestion_text TEXT,
  ai_provider VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create index
CREATE INDEX idx_ai_suggestions_event_id ON ai_suggestions(event_id);
```

#### 2.5 Create EVENT_INVITATIONS Table (Optional)

```sql
CREATE TABLE event_invitations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  invitee_email VARCHAR(255) NOT NULL,
  status ENUM ('pending', 'accepted', 'declined') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create index
CREATE INDEX idx_event_invitations_event_id ON event_invitations(event_id);
```

---

## 🔐 Step 3: Enable Row-Level Security (RLS)

RLS ensures users can only access their own data.

### 3.1 Enable RLS on All Tables

In Supabase Console:
1. Go to **Authentication** → **Policies**
2. For each table, enable **Row Level Security**

### 3.2 Create RLS Policies

#### For USERS Table:

```sql
-- Users can view their own profile
CREATE POLICY "Users can view own profile" ON users
  FOR SELECT USING (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users can update own profile" ON users
  FOR UPDATE USING (auth.uid() = id);
```

#### For EVENTS Table:

```sql
-- Users can see their own events
CREATE POLICY "Users can view own events" ON events
  FOR SELECT USING (auth.uid() = user_id);

-- Users can create events
CREATE POLICY "Users can create events" ON events
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Users can update their own events
CREATE POLICY "Users can update own events" ON events
  FOR UPDATE USING (auth.uid() = user_id);

-- Users can delete their own events
CREATE POLICY "Users can delete own events" ON events
  FOR DELETE USING (auth.uid() = user_id);

-- Admins can view all events
CREATE POLICY "Admins can view all events" ON events
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
  );
```

#### For EVENT_TASKS Table:

```sql
-- Users can manage tasks for their events
CREATE POLICY "Users can view event tasks" ON event_tasks
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM events 
      WHERE events.id = event_tasks.event_id 
      AND events.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can manage event tasks" ON event_tasks
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM events 
      WHERE events.id = event_id 
      AND events.user_id = auth.uid()
    )
  );
```

---

## 🔑 Step 4: Setup Authentication

### 4.1 Enable Email/Password Auth
1. Go to **Authentication** → **Providers**
2. Enable **Email/Password**
3. Configure email templates if needed

### 4.2 Setup Google OAuth

#### Get Google Credentials:
1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Create new project or select existing
3. Enable **Google+ API**
4. Create OAuth 2.0 credentials:
   - Application type: Web application
   - Authorized redirect URIs: `https://your-supabase-url.supabase.co/auth/v1/callback`

#### Add to Supabase:
1. In Supabase Console: **Authentication** → **Providers**
2. Enable **Google**
3. Paste **Client ID** and **Client Secret**

---

## 📱 Step 5: Configure Google Sign-In in Flutter

### Update android/app/build.gradle
```gradle
android {
    ...
    compileSdkVersion 34
}

dependencies {
    ...
    implementation 'com.google.android.gms:play-services-auth:20.7.0'
}
```

### Update ios/Podfile
```ruby
platform :ios, '11.0'

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
  end
end
```

### Add Google Sign-In Configuration

**android/app/src/main/AndroidManifest.xml:**
```xml
<manifest ...>
    ...
    <application ...>
        ...
        <activity android:name="com.google.android.gms.auth.api.signin.internal.SignInHubActivity" />
    </application>
</manifest>
```

**ios/Runner/Info.plist:**
```xml
<dict>
    ...
    <key>CFBundleURLTypes</key>
    <array>
        <dict>
            <key>CFBundleURLSchemes</key>
            <array>
                <string>com.googleusercontent.apps.YOUR-CLIENT-ID</string>
            </array>
        </dict>
    </array>
</dict>
```

---

## 🛠️ Step 6: Get Flutter Packages

Run in terminal:
```bash
flutter pub get
flutter pub upgrade
```

---

## ✅ Step 7: Verify Setup

Run the app:
```bash
flutter run
```

### Test Checklist:
- [ ] App starts without errors
- [ ] Can navigate to login screen
- [ ] Can navigate to signup screen
- [ ] Form validation works
- [ ] Email/password fields accept input

---

## 🚀 What's Ready for Phase 3

After completing these steps, you'll have:
✅ Supabase database with 5 tables
✅ Row-Level Security configured
✅ Email/Password authentication
✅ Google Sign-In ready
✅ Flutter app with clean architecture
✅ Login/Signup screens with validation

---

## 📋 PHASE 3 WILL INCLUDE:

1. **Update main.dart** to use new architecture
2. **Implement role-based navigation** (Admin/User)
3. **Create splash screen** with auth check
4. **Test authentication flow** end-to-end
5. **Create home screens** for different roles

---

## 🆘 Troubleshooting

### Tables not appearing in console?
- Refresh the page
- Check SQL execution for errors
- Verify tables were created: `SELECT * FROM information_schema.tables;`

### Google Sign-In not working?
- Verify OAuth credentials in Supabase
- Check Android/iOS configuration
- Ensure redirect URIs are correct

### Authentication failing?
- Check Row-Level Security policies
- Verify user exists in database
- Check network connectivity

---

## 📚 Additional Resources

- [Supabase Docs](https://supabase.com/docs)
- [Flutter Supabase](https://supabase.com/docs/reference/flutter/introduction)
- [Google Sign-In for Flutter](https://pub.dev/packages/google_sign_in)
- [Provider Pattern](https://pub.dev/packages/provider)

---

**PHASE 2 is complete! Ready for Phase 3? 🎉**
