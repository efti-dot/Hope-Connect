# AI Data Consent Implementation (Apple Requirement)

## Overview
Implemented Apple's requirement for explicit user consent before sending data to OpenAI. The consent is handled **locally only** using `GetStorage` - **no backend changes required**.

---

## Implementation Summary

### 1. **UserProfile Model** (edit_profile_controller.dart)
- Added `aiDataConsent: bool?` field to store consent status
- Updated `fromJson()` and `toJson()` methods
- Updated `copyWith()` method

### 2. **EditProfileController** (edit_profile_controller.dart)
- Added `RxBool aiDataConsent = false.obs` observable
- Added `_loadAIConsentFromStorage()` - loads consent from local storage on init
- Added `_saveAIConsentToStorage()` - saves consent to local storage
- Updated `_initialize()` to call `_loadAIConsentFromStorage()`
- Updated `_populateFormFields()` to set consent from profile (fallback)

**Local Storage Key:** `ai_data_consent`

### 3. **Profile Page** (profile_page.dart)
- Added AI Data Sharing toggle switch below user email
- Toggle saves directly to local storage when changed
- Shows description: "Allow AI to process your data for better assistance"
- No API calls triggered

### 4. **HomeController** (home_controller.dart)
- Added `RxBool aiDataConsent = false.obs` to track consent status
- Added `_loadAIConsentFromStorage()` method
- Updated `onInit()` to load consent from storage when user logs in
- Updated `sendMessage()` to check consent before sending message to OpenAI

### 5. **Chat Message Sending Logic** (home_controller.dart)
```dart
void sendMessage() async {
  final messageContent = textController.text.trim();
  if (messageContent.isEmpty) return;

  // ✅ Check AI data consent before sending message
  if (isLoggedIn.value && !aiDataConsent.value) {
    Get.snackbar(
      "AI Data Sharing Not Enabled",
      "Please enable AI data sharing in your profile settings to use the chatbot.",
      backgroundColor: AppColors.background,
      snackPosition: SnackPosition.TOP,
    );
    return; // Prevent message from being sent to OpenAI
  }
  
  // ... rest of sendMessage logic
}
```

---

## User Flow

### For Logged-in Users
1. User opens profile page
2. Sees "AI Data Sharing" toggle (defaults to OFF)
3. If toggle is OFF and user tries to send message:
   - Message is blocked
   - Snackbar shown: "Please enable AI data sharing in your profile settings to use the chatbot"
4. User goes to profile and enables toggle
5. Consent saved to local storage (`GetStorage`)
6. User can now send messages to AI

### For Guest Users
- Guest users skip login, so `isLoggedIn.value` is false
- Consent check is bypassed for guests
- Guests can use chatbot without restriction

---

## Data Storage

**Storage Type:** GetStorage (Local device storage)
**Key:** `ai_data_consent`
**Value:** `true` (enabled) or `false` (disabled)
**Persistence:** Stored locally, survives app restart

---

## Files Modified

✅ `lib/app/modules/edit_profile/controllers/edit_profile_controller.dart`
- UserProfile model
- EditProfileController methods

✅ `lib/app/modules/edit_profile/views/profile_page.dart`
- Added AI Data Sharing toggle UI
- Direct local storage save

✅ `lib/app/modules/home/controllers/home_controller.dart`
- Added consent loading on init
- Added consent check in sendMessage()

---

## Testing

1. **Enable Consent:**
   - Login to app
   - Go to Profile page
   - Toggle "AI Data Sharing" ON
   - Try sending message in chat - should work

2. **Disable Consent:**
   - Go to Profile page
   - Toggle "AI Data Sharing" OFF
   - Try sending message in chat - should show snackbar and block message

3. **Persist After Restart:**
   - Change consent setting
   - Close and reopen app
   - Setting should be remembered

4. **Guest Users:**
   - Skip login
   - Use chatbot without consent requirement

---

## Compliance

✅ Apple App Store Requirement: Explicit consent before AI data sharing
✅ No backend changes needed
✅ Consent stored locally on device
✅ User can toggle at any time in profile settings
✅ Blocks OpenAI API calls if consent not given

---

## Notes

- This is **local-only** consent handling - no backend sync
- If user logs in on multiple devices, consent setting is separate per device
- Future: Can be extended to sync with backend if needed
- Private methods use underscore prefix: `_loadAIConsentFromStorage()`, `_saveAIConsentToStorage()`

