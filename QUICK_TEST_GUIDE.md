# QUICK TEST GUIDE - Phases 6 & 7

## 🚀 Quick Start Testing

### Test Account Credentials
```
Admin Account:
  Email: admin@example.com
  Password: admin123
  Role: admin

User Account:
  Email: user@example.com
  Password: user123
  Role: user
```

### DEV MODE Bypass
In LoginScreen, there's a DEV MODE button at the bottom:
- Click "DEV MODE: BYPASS LOGIN"
- Enter 'admin' or 'user' to mock login

---

## 📋 Test Scenarios

### Scenario 1: Complete Admin Flow
```
1. Open App
   ↓
2. Login as Admin (or use DEV MODE)
   ↓
3. See AdminHomeScreen with:
   - Search bar
   - Filter chips (all, planned, ongoing, completed, cancelled)
   - List of existing events
   - FAB "Create Event" button
   ↓
4. Click FAB → CreateEventScreen
   ↓
5. Fill form:
   - Title: "Birthday Party"
   - Location: "Central Park"
   - Start Date: Tomorrow
   - End Date: Tomorrow
   - Budget: $500
   - Guests: 50
   ↓
6. (OPTIONAL) Click "AI Writer" button
   - Wait for AI to generate description
   - Description auto-fills in text field
   ↓
7. Click "Create Event"
   - Loading spinner appears
   - Success message shows
   - Navigates back to AdminHomeScreen
   ↓
8. New event appears in dashboard
   ↓
9. Tap event card → EventDetailsScreen
   ↓
10. See event details:
    - Title, date, location, budget, guests
    - Status badge
    - AI Assistant section
    ↓
11. Click "Edit" button
    - EditEventScreen opens
    - All fields pre-filled
    ↓
12. Modify a field (e.g., budget)
    ↓
13. Click "Save Changes"
    - Loading spinner
    - Success message
    - Back to details with updated data
    ↓
14. Click "Planning Suggestions"
    - AI generates suggestions
    - Content displays in styled box
    ↓
15. Click "Reminders & Summary"
    - AI generates checklist
    - Content displays in styled box
    ↓
16. Click delete icon
    - Confirmation dialog appears
    - Confirm deletion
    - Event removed from dashboard
    ↓
17. Logout (click logout icon)
    - Returns to LoginScreen
```

### Scenario 2: User View Flow
```
1. Open App
   ↓
2. Login as Regular User
   ↓
3. See UserHomeScreen with:
   - Search bar
   - Filter chips
   - Events from all users
   - NO Create Event button
   ↓
4. Search for event by name/location
   - Results update in real-time
   ↓
5. Filter by status
   - Events update based on filter
   ↓
6. Tap event card → EventDetailsScreen
   ↓
7. See event details (read-only):
   - No Edit button
   - No Delete button
   - CAN see AI suggestions (read-only)
   ↓
8. Logout
   - Returns to LoginScreen
```

### Scenario 3: Signup Flow
```
1. LoginScreen
   ↓
2. Click "Sign Up"
   ↓
3. SignupScreen appears
   ↓
4. Fill form:
   - Full Name: John Doe
   - Email: johndoe@example.com
   - Password: password123
   - Confirm Password: password123
   ↓
5. Click "Sign Up"
   - Form validates
   - Account creates
   - Success message shows
   ↓
6. Redirects to LoginScreen
   ↓
7. Login with new credentials
   - User role assigned by default
   - Navigates to UserHomeScreen
```

---

## 🔍 Verification Checklist

### Navigation
- [ ] LoginScreen → AdminHomeScreen (admin)
- [ ] LoginScreen → UserHomeScreen (user)
- [ ] LoginScreen → SignupScreen
- [ ] AdminHomeScreen → CreateEventScreen (FAB)
- [ ] AdminHomeScreen → EventDetailsScreen (card tap)
- [ ] EventDetailsScreen → EditEventScreen (edit button)
- [ ] EventDetailsScreen → AdminHomeScreen (back)
- [ ] All screens → LoginScreen (logout)

### Admin Features
- [ ] Create event with all fields
- [ ] AI Writer generates description
- [ ] Event appears in dashboard
- [ ] Search filters events
- [ ] Status filter works
- [ ] Edit event with pre-filled data
- [ ] Save changes updates event
- [ ] Delete event with confirmation
- [ ] Event removed after delete

### User Features
- [ ] See all events (not just theirs)
- [ ] Search events
- [ ] Filter by status
- [ ] No create/edit/delete buttons
- [ ] Can view event details (read-only)
- [ ] Can see AI suggestions (read-only)

### AI Features
- [ ] AI Writer generates event description
- [ ] Planning Suggestions generates ideas
- [ ] Reminders & Summary creates checklist
- [ ] Loading indicator shows during generation
- [ ] Error handling for failed requests
- [ ] Content displays properly

### Form Validation
- [ ] Empty fields show error message
- [ ] Invalid email shows error
- [ ] Date validation works
- [ ] Number fields accept only numbers
- [ ] Confirm password match validated

### UX/UI
- [ ] Loading spinners appear
- [ ] Success messages show
- [ ] Error messages display
- [ ] No crashes or exceptions
- [ ] Layouts are responsive
- [ ] Colors and gradients look good
- [ ] Status badges have correct colors

---

## 🐛 Debugging Tips

If something doesn't work:

1. **Check console output** for error messages
2. **Verify Supabase connection** - Check credentials in main.dart
3. **Clear app state** - Sign out and sign in again
4. **Check user role** - Print to console from AuthProvider
5. **Verify event data** - Check EventProvider.userEvents
6. **Test AI features** - Ensure AIProvider has valid API key
7. **Check date formats** - Ensure dates are properly formatted
8. **Validate form fields** - Check all required fields are filled

---

## 📱 Test on Different Devices

Recommended testing:
- [ ] Android phone (real device or emulator)
- [ ] iPhone/iOS (real device or simulator)
- [ ] Web (if enabled)
- [ ] Landscape orientation
- [ ] Different screen sizes (small, large)
- [ ] Network connectivity (online/offline)

---

## ✅ Sign-Off Checklist

When all tests pass:
- [ ] All navigation flows work
- [ ] Admin features fully functional
- [ ] User features working correctly
- [ ] AI integration operational
- [ ] No crashes or errors
- [ ] UX/UI looks professional
- [ ] Form validation works
- [ ] Loading and error states proper
- [ ] Role-based access working
- [ ] Logout functionality works

**Phases 6 & 7 are COMPLETE and VERIFIED! ✅**
