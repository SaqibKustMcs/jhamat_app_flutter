# Community Posts Module

A complete community posts module for the Flutter app with modern UI and features similar to Instagram/Twitter.

## 📁 File Structure

```
src/community/
├── community_controller.dart       # Main controller with state management
├── community_list_screen.dart      # Main feed screen showing all posts
├── create_post_screen.dart         # Screen for creating new posts
├── post_detail_screen.dart         # Detailed post view with comments
├── models/
│   ├── post_model.dart            # Post data model with all types
│   ├── comment_model.dart         # Comment data model
│   └── poll_option_model.dart     # Poll option model
└── widgets/
    ├── post_item.dart             # Individual post widget for feed
    └── poll_post_widget.dart      # Interactive poll widget
```

## 🎯 Features Implemented

### 1. **Community Feed (Posts UI)**
- ✅ Scrollable list of all community posts
- ✅ Post types: Text, Image, Video, Poll
- ✅ User profile images, names, and timestamps
- ✅ Like, Comment, and Share icons with live counts
- ✅ Pull-to-refresh and pagination support
- ✅ Tap to navigate to detailed post view

### 2. **Create Post Screen**
- ✅ Post type selector (Text/Image/Video/Poll)
- ✅ Text input for descriptions and questions
- ✅ Media picker for images and videos
- ✅ Poll creation with up to 5 options
- ✅ Form validation and success feedback

### 3. **Poll (Question) UI**
- ✅ Interactive voting with visual feedback
- ✅ Percentage bars with smooth animations
- ✅ Disabled state after voting
- ✅ Result display with vote counts

### 4. **Post Detail Screen**
- ✅ Full post view with all content types
- ✅ Comments section with replies
- ✅ Real-time comment interactions
- ✅ All post actions (like, comment, share)

### 5. **Comments System**
- ✅ Nested comments with replies
- ✅ Real-time comment updates
- ✅ Comment liking functionality

## 🚀 How to Integrate

### Step 1: Add to Profile Section

In your existing profile screen, add a "Community" tab or button:

```dart
// In your profile screen
ElevatedButton(
  onPressed: () => Get.to(() => const CommunityListScreen()),
  child: Text('Community'),
)
```

### Step 2: Initialize Controller

In your main app initialization (main.dart or app.dart):

```dart
void main() {
  // ... existing initialization
  
  // Initialize CommunityController
  Get.put(CommunityController());
  
  runApp(MyApp());
}
```

### Step 3: Backend API Integration

The module expects these API endpoints:

```
GET /posts?page=1&limit=10          # Get posts with pagination
POST /posts                         # Create new post
POST /posts/{id}/like               # Like/unlike post
POST /posts/{id}/vote               # Vote on poll
GET /posts/{id}/comments            # Get post comments
POST /posts/{id}/comments           # Add comment
```

### Step 4: Required Dependencies

Ensure these packages are in your `pubspec.yaml`:

```yaml
dependencies:
  get: ^4.6.6
  dio: ^5.3.2
  image_picker: ^1.0.4
  # ... other existing dependencies
```

## 🎨 UI/UX Features

- **Modern Design**: Clean, Instagram-like interface
- **Responsive**: Works on all screen sizes
- **Animations**: Smooth transitions and loading states
- **Interactive Elements**: Touch feedback and hover states
- **Accessibility**: Proper contrast and touch targets

## 📱 Post Types Supported

1. **Text Posts**: Simple text-based posts
2. **Image Posts**: Single or multiple images with carousel
3. **Video Posts**: Video content with preview player
4. **Poll Posts**: Interactive polls with voting and results

## 🔧 Customization

### Colors
All colors are imported from your existing `lib/Constants/colors.dart`:
- `primaryColor` - Main accent color
- `darkGrey` - Text colors
- `lightGrey` - Backgrounds and borders
- `background` - Screen backgrounds

### Styling
Uses consistent `"Nunito Sans"` font family throughout, matching your app's design system.

## 🚨 Important Notes

1. **API Integration**: The controller expects specific API response formats. Adjust the `fromJson` methods in models if your backend returns different structures.

2. **File Upload**: The `UploadMediaService` is used for media uploads. Ensure it's properly configured for your backend.

3. **Authentication**: User ID is retrieved from `SharedPrefs`. Make sure this is available.

4. **Navigation**: Uses GetX navigation. Replace with your preferred navigation if needed.

## 🔗 Integration with Existing Code

The module is designed to work alongside your existing codebase:
- Uses existing color constants
- Uses existing data service patterns
- Follows your existing controller patterns with GetX
- Uses existing media upload service

No modifications were made to your existing `lib/` folder as requested.
