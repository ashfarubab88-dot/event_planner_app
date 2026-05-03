# VISUAL FLOW DIAGRAMS - Phases 6 & 7

## 📊 App Flow Diagram

```
┌──────────────────────────────────────────────────┐
│           APP INITIALIZATION                     │
│    • Supabase Connection                        │
│    • Provider Setup                             │
│    • Theme Loading                              │
└──────────────┬───────────────────────────────────┘
               │
               ▼
┌──────────────────────────────────────────────────┐
│           AuthWrapper Component                  │
│    • Check Authentication Status                │
│    • Check User Role                            │
└──────────────┬───────────────────────────────────┘
               │
       ┌───────┴────────┬──────────────┐
       │                │              │
    NO AUTH          ADMIN           USER
       │             ROLE            ROLE
       │                │              │
       ▼                ▼              ▼
   ┌────────┐    ┌──────────────┐  ┌─────────────┐
   │ Login  │    │   Admin      │  │    User     │
   │Screen  │    │   Dashboard  │  │   Home      │
   └────┬───┘    └──────┬───────┘  └──────┬──────┘
        │                │                 │
        │ Signup Link    │ Create FAB     │ Browse
        │                │                │
        ▼                ▼                ▼
   ┌────────┐    ┌─────────────────┐  ┌──────────────┐
   │Signup  │    │ Create Event    │  │   Search &   │
   │Screen  │    │ Screen          │  │   Filter     │
   └────────┘    └────────┬────────┘  └──────┬───────┘
                          │                   │
                          ▼                   ▼
                   ┌──────────────────┐  ┌─────────────┐
                   │ Event Created    │  │ Event Card  │
                   │ Show in Dashboard│  │ Tap → Show  │
                   └────────┬─────────┘  └──────┬──────┘
                            │                   │
                            └───────┬───────────┘
                                    │
                                    ▼
                         ┌──────────────────────┐
                         │ Event Details Screen │
                         │  • View Details      │
                         │  • Edit (Admin)      │
                         │  • Delete (Admin)    │
                         │  • AI Features       │
                         └──────────┬───────────┘
                                    │
                    ┌───────────────┴────────────────┐
                    │                                │
               ADMIN ONLY                      ALL USERS
                    │                                │
        ┌───────────┴──────────┐         ┌─────────────────┐
        │                      │         │                 │
        ▼                      ▼         ▼                 ▼
   ┌─────────┐        ┌──────────────┐  ┌──────────┐  ┌────────────┐
   │  Edit   │        │   Delete     │  │Planning  │  │ Reminders  │
   │ Event   │        │ Confirmation │  │ AI       │  │ AI         │
   └─────────┘        └──────────────┘  │ Suggestions│ │ Summary   │
        │                      │         └──────────┘  └────────────┘
        │                      │              │              │
        └──────────┬───────────┘              │              │
                   │                         └──────┬───────┘
                   ▼                                │
            ┌─────────────┐                        ▼
            │Back to      │            ┌─────────────────┐
            │Details      │            │AI Generated     │
            │(Updated)    │            │Content Display  │
            └─────────────┘            └─────────────────┘
```

---

## 🔄 User Registration & Login Flow

```
START
  │
  ▼
┌──────────────┐
│ LoginScreen  │
│              │
│ • Email      │──────────────────────────────────┐
│ • Password   │                                  │
│ • OAuth      │                                  │
└────┬─────────┘                                  │
     │                                            │
     │ NEW USER?                                  │
     │ Click "Sign Up"                            │
     ▼                                            │
┌──────────────┐                                  │
│SignupScreen  │                                  │
│              │                                  │
│• Full Name   │                                  │
│• Email       │                                  │
│• Password    │                                  │
│• Confirm Pass│                                  │
│• Terms       │                                  │
└────┬─────────┘                                  │
     │                                            │
     │ Click "Sign Up"                            │
     ▼                                            │
┌──────────────────┐                              │
│ Validate Form    │                              │
│ • All fields     │                              │
│ • Email format   │                              │
│ • Password match │                              │
└────┬─────────────┘                              │
     │                                            │
     │ VALID ✓                                    │
     ▼                                            │
┌──────────────────┐                              │
│Create User       │                              │
│Account in        │                              │
│Supabase          │                              │
└────┬─────────────┘                              │
     │                                            │
     │ SUCCESS ✓                                  │
     ▼                                            │
┌──────────────────────┐                          │
│ Show Success Message │                          │
│ "Account Created!"   │                          │
└────┬─────────────────┘                          │
     │                                            │
     │ Navigate to LoginScreen                    │
     │                                            │
     └─────────────────────────────────────────────┘
                                                  │
                              │ EXISTING USER
                              │ Click "Sign In"
                              │
                              ▼
                         ┌──────────────────┐
                         │Validate Inputs   │
                         │ • Email format   │
                         │ • Password req'd │
                         └────┬─────────────┘
                              │
                              │ VALID ✓
                              ▼
                         ┌──────────────────┐
                         │Authenticate with │
                         │Supabase          │
                         └────┬─────────────┘
                              │
                    ┌─────────┴──────────┐
                    │                    │
              SUCCESS ✓            FAILED ✗
                    │                    │
                    ▼                    ▼
             ┌──────────────┐   ┌────────────────┐
             │Get User Role │   │Show Error      │
             │from DB       │   │Message         │
             └────┬─────────┘   └────────────────┘
                  │
        ┌─────────┴─────────┐
        │                   │
     ADMIN               USER
        │                   │
        ▼                   ▼
   ┌──────────┐      ┌────────────┐
   │Admin     │      │User Home   │
   │Dashboard │      │Screen      │
   └──────────┘      └────────────┘
```

---

## 🎯 Admin Event Creation Flow

```
AdminHomeScreen
        │
        │ Click FAB
        │ "Create Event"
        ▼
┌───────────────────────────┐
│ CreateEventScreen         │
│                           │
│ FORM SECTION 1: BASICS    │
│ • Title (required)        │
│ • Description (optional)  │
│   - Has "AI Writer" btn   │
│   - Generates via Gemini  │
└──────────┬────────────────┘
           │
    ┌──────┴──────┐
    │              │
 AI Writer       SKIP
 Button Click     │
    │              │
    ▼              │
┌─────────────┐    │
│ Show Dialog │    │
│ "Gemini is  │    │
│  writing..."│    │
└──────┬──────┘    │
       │           │
       │ AI API    │
       │ Generates │
       │ Text      │
       ▼           │
┌──────────────────┤
│Auto-fill Text    │
│in Description    │
│Field             │
└──────────────────┤
                   │
FORM SECTION 2: LOGISTICS
├─ Location (optional)
├─ Start Date (date picker)
├─ End Date (date picker)
├─ Budget (number)
├─ Guests (number)
│
▼
┌──────────────────┐
│Validate Form:    │
│✓ Title present   │
│✓ Dates valid     │
│✓ End > Start     │
│✓ Budget >= 0     │
│✓ Guests >= 0     │
└────┬─────────────┘
     │
     │ VALID ✓
     ▼
┌──────────────────┐
│ Show Loading     │
│ Indicator        │
│ "Creating..."    │
└────┬─────────────┘
     │
     │ Save to Supabase
     │ via EventProvider
     ▼
┌──────────────────┐
│ Event Saved ✓    │
│ Show Success     │
│ Snackbar         │
└────┬─────────────┘
     │
     │ Pop back
     ▼
┌──────────────────┐
│ AdminHomeScreen  │
│ • Event appears  │
│   in list        │
│ • Can edit/delete│
│ • Can view      │
│   details        │
└──────────────────┘
```

---

## 📝 Admin Event Editing Flow

```
EventDetailsScreen
        │
   ADMIN ONLY
        │
        │ Click "Edit" Button
        ▼
┌───────────────────────────┐
│ EditEventScreen           │
│                           │
│ ALL FIELDS PRE-FILLED:    │
│ • Title = event.name      │
│ • Description = event.desc│
│ • Location = event.loc    │
│ • Start Date = event.start│
│ • End Date = event.end    │
│ • Budget = event.budget   │
│ • Guests = event.guests   │
│ • Status = event.status   │
│   (dropdown selector)     │
└──────────┬────────────────┘
           │
           │ User edits fields
           │
           ▼
┌──────────────────┐
│ Click            │
│ "Save Changes"   │
└────┬─────────────┘
     │
     ▼
┌──────────────────┐
│Validate Form     │
│ • Title present  │
│ • Dates valid    │
│ • Numbers OK     │
└────┬─────────────┘
     │
     │ VALID ✓
     ▼
┌──────────────────┐
│Show Loading      │
│"Saving..."       │
└────┬─────────────┘
     │
     │ Update in Supabase
     │ via EventProvider
     ▼
┌──────────────────┐
│Success! ✓        │
│Show Snackbar     │
│"Event Updated"   │
└────┬─────────────┘
     │
     │ Pop back
     ▼
┌──────────────────┐
│EventDetailsScreen│
│• Shows updated   │
│  data            │
│• Refresh from DB │
└──────────────────┘
```

---

## 🗑️ Event Deletion Flow

```
EventDetailsScreen
        │
   ADMIN ONLY
        │
        │ Click "Delete" Button
        │ (trash icon)
        ▼
┌──────────────────────────┐
│ Confirmation Dialog      │
│                          │
│ Title: "Delete Event"    │
│ Message:                 │
│ "Are you sure?           │
│  This cannot be undone." │
│                          │
│ [Cancel]  [Delete]       │
└──┬───────────────┬───────┘
   │               │
Cancel          Delete
   │               │
   │ Do Nothing     │ Click Delete
   │               │
   ▼               ▼
┌──────┐    ┌──────────────┐
│Close │    │Show Loading  │
│Dialog│    │"Deleting..." │
└──────┘    └────┬─────────┘
                 │
                 │ Delete from Supabase
                 │ via EventProvider
                 ▼
            ┌──────────────┐
            │Success! ✓    │
            └────┬─────────┘
                 │
                 │ Pop back
                 ▼
            ┌──────────────────┐
            │AdminHomeScreen   │
            │• Event removed   │
            │  from list       │
            │• Reload data     │
            └──────────────────┘
```

---

## 🤖 AI Features Flow

```
EventDetailsScreen
        │
        │ AI Features Section
        │
        ├─────────────────────────────┐
        │                             │
        ▼                             ▼
┌─────────────────────┐    ┌──────────────────────┐
│Planning Suggestions │    │Reminders & Summary   │
│                     │    │                      │
│"Get AI advice on    │    │"Generate a checklist │
│budget & logistics"  │    │ of reminders"        │
│                     │    │                      │
│[Generate]           │    │[Generate]            │
└────┬────────────────┘    └────────┬─────────────┘
     │                              │
     │ Click "Generate"             │ Click "Generate"
     │                              │
     ▼                              ▼
┌──────────────────┐         ┌──────────────────┐
│Show Loading      │         │Show Loading      │
│"Thinking..."     │         │"Thinking..."     │
└────┬─────────────┘         └────┬─────────────┘
     │                            │
     │ Call AIProvider            │ Call AIProvider
     │ generateEventSuggestions() │ generateEventSummary()
     │                            │
     ▼                            ▼
┌──────────────────┐        ┌──────────────────┐
│Gemini API        │        │Gemini API        │
│                  │        │                  │
│Input:            │        │Input:            │
│• Event name      │        │• Event name      │
│• Budget          │        │• Start/End dates │
│• Guests          │        │• Description     │
│• Venue           │        │• Guest count     │
│• Type            │        │                  │
│                  │        │                  │
│Output:           │        │Output:           │
│Suggestions       │        │Checklist items   │
└────┬─────────────┘        └────┬─────────────┘
     │                            │
     │ Response received          │ Response received
     ▼                            ▼
┌──────────────────┐        ┌──────────────────┐
│Hide Loading      │        │Hide Loading      │
│Display Content   │        │Display Content   │
│in styled box     │        │in styled box     │
│                  │        │                  │
│✓ Budget tips     │        │✓ Task list       │
│✓ Vendor ideas    │        │✓ Reminders       │
│✓ Recommendations │        │✓ Timeline        │
│                  │        │                  │
│[Generate] again  │        │[Generate] again  │
└──────────────────┘        └──────────────────┘
```

---

## 🔐 Role-Based Access Control

```
User Authenticated
        │
        ├─ Role = "admin"
        │  ├─→ AdminHomeScreen
        │  ├─→ Can CREATE events
        │  ├─→ Can EDIT events
        │  ├─→ Can DELETE events
        │  └─→ Full event management
        │
        └─ Role = "user"
           ├─→ UserHomeScreen
           ├─→ Can VIEW all events
           ├─→ Can SEARCH events
           ├─→ Can FILTER events
           ├─→ Can VIEW details
           └─→ NO create/edit/delete
```

---

## 💾 Data Synchronization

```
UI Layer              Provider Layer         Service Layer        Database
═════════════════════════════════════════════════════════════════════════════

CreateEventScreen
    │
    │ Submit form
    ▼
EventProvider.createEvent()
    │
    │ Call
    ▼
EventService.createEvent()
    │
    │ API call
    ▼
Supabase (PostgreSQL)
    │
    │ Insert event
    ▼
Event stored ✓
    │
    │ Return success
    ▼
EventProvider.notifyListeners()
    │
    │ Rebuild
    ▼
AdminHomeScreen updates
    │
    │ New event appears
    ▼
User sees new event ✓
```

---

This comprehensive flow visualization covers all major user interactions and data flows in Phases 6 & 7.
