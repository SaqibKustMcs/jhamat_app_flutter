# 🚀 Community Module Integration Guide

## Quick Integration Steps

### 1. Initialize Controller in main.dart

Add this to your `main.dart` file:

```dart
import 'src/community/community_controller.dart';

void main() {
  // ... existing initialization
  
  // Initialize Community Controller
  Get.put(CommunityController());
  
  runApp(MyApp());
}
```

### 2. Add Community Button to Profile

In your `myProfile.dart` file, find where you have other action buttons and add:

```dart
// Add this import at the top
import '../../../src/community/community_list_screen.dart';

// Add this button in your profile action section
ElevatedButton(
  onPressed: () => Get.to(() => const CommunityListScreen()),
  style: ElevatedButton.styleFrom(
    backgroundColor: primaryColor.value,
    foregroundColor: Colors.white,
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.people, size: 20),
      SizedBox(width: 8),
      Text('Community'),
    ],
  ),
),
```

### 3. Backend API Endpoints

Your backend should support these endpoints (already documented in the NestJS docs you have):

- `GET /posts` - Get community posts with pagination
- `POST /posts` - Create new post
- `POST /posts/{id}/like` - Like/unlike post  
- `POST /posts/{id}/vote` - Vote on poll
- `GET /posts/{id}/comments` - Get post comments
- `POST /posts/{id}/comments` - Add comment

## 🎯 What You Get

✅ **Complete Community Feed** - Scrollable posts like Instagram  
✅ **Create Post Screen** - Text, Image, Video, Poll support  
✅ **Interactive Polls** - Voting with animations  
✅ **Comments System** - Nested comments with replies  
✅ **Real-time Updates** - Live like/comment counts  
✅ **Modern UI** - Matches your app's design system  

## 🔧 Customization

The module uses your existing:
- Color constants from `lib/Constants/colors.dart`
- Font family: `"Nunito Sans"`
- GetX state management
- DataService for API calls
- UploadMediaService for file uploads

Everything integrates seamlessly with your existing codebase without modifying your `lib/` folder as requested.
