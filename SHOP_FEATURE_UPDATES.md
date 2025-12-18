# Shop Feature Updates

## Overview
This document describes the updates made to the shop creation feature, including bug fixes and the conditional display of shop options.

## Changes Made

### 1. Fixed Image Upload Null Error ✅

**Problem:** Getting "Null check operator used on a null value" when uploading images.

**Solution:** Added comprehensive error handling in `UploadMediaService`:

```dart
Future<String> callUploadMedia(...) async {
  Response response = await DataService().uploadImage(...);
  
  // Check if response.data is null
  if (response.data == null) {
    throw Exception('Image upload failed: No response data');
  }
  
  // Check if response.data is a Map
  if (response.data is! Map) {
    throw Exception('Image upload failed: Invalid response format');
  }
  
  // Check if url field exists
  if (response.data['url'] == null) {
    throw Exception('Image upload failed: No URL in response');
  }
  
  return response.data['url'];
}
```

**Benefits:**
- Clear error messages showing exactly what failed
- Prevents app crashes with proper exception handling
- Easier debugging with specific error logs

---

### 2. Conditional Shop Button Display ✅

**Feature:** Show different buttons based on whether user has a shop:
- **"Create Your Shop"** - If user has NO shop
- **"My Shop"** - If user already has a shop

**Implementation:**

#### ShopController Updates (`shop_controller.dart`)

**New Observable Variables:**
```dart
final hasShop = false.obs;
final isCheckingShop = false.obs;
```

**New Method - Check User Has Shop:**
```dart
Future<void> checkUserHasShop() async {
  try {
    isCheckingShop.value = true;
    final shops = await _shopApiService.getMyShops();
    myShops.value = shops;
    hasShop.value = shops.isNotEmpty;
    print('✅ User has ${shops.length} shop(s)');
  } catch (e) {
    print('Error checking user shops: $e');
    hasShop.value = false;
  } finally {
    isCheckingShop.value = false;
  }
}
```

**New Method - Open My Shop:**
```dart
void openMyShop() {
  if (myShops.isNotEmpty) {
    final shop = myShops.first;
    print('🏪 Opening shop: ${shop.shopName}');
    // Shows "Coming Soon" message (placeholder for shop dashboard)
    Get.snackbar(
      'Coming Soon',
      'Shop dashboard for "${shop.shopName}" will be available soon!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue.shade400,
      colorText: Colors.white,
    );
  }
}
```

**Controller Initialization:**
```dart
@override
void onInit() {
  super.onInit();
  // Check if user has a shop on initialization
  checkUserHasShop();
  
  // Load initial data
  fetchVillages();
  fetchShopCategories();
  
  // Setup search listeners
  villageSearchController.addListener(_onVillageSearchChanged);
  categorySearchController.addListener(_onCategorySearchChanged);
}
```

**Shop Creation Update:**
After successful shop creation, the controller now:
1. Creates the shop
2. Shows success message
3. **Updates shop status** by calling `checkUserHasShop()`
4. Navigates back to profile

This ensures the profile screen immediately shows "My Shop" instead of "Create Your Shop".

---

#### MyProfile Screen Updates (`myProfile.dart`)

**Initialize ShopController:**
```dart
class _MyProfileState extends State<MyProfile> {
  late ShopController shopController;

  @override
  void initState() {
    super.initState();
    // Initialize shop controller
    if (Get.isRegistered<ShopController>()) {
      shopController = Get.find<ShopController>();
    } else {
      shopController = Get.put(ShopController());
    }
  }
}
```

**Dynamic Profile List:**
```dart
List getProfileList() {
  return [
    // ... other options ...
    
    // Conditionally show shop option
    shopController.hasShop.value
      ? {"image": "assets/images/s2.png", "title": "My Shop", "screenRoute": "my-shop", "icon": Icons.store}
      : {"image": "assets/images/s2.png", "title": "Create Your Shop", "screenRoute": "create-shop", "icon": Icons.store},
    
    // ... other options ...
  ];
}
```

**Reactive ListView:**
```dart
child: Obx(() => ListView.builder(
  itemCount: getProfileList().length,
  itemBuilder: (context, index) {
    final profileList = getProfileList();
    // ... build items ...
  },
))
```

The `Obx` widget ensures the list rebuilds when `hasShop` changes.

**Route Handling:**
```dart
if (profileList[index]["screenRoute"] == "create-shop") {
  Navigator.push(context, MaterialPageRoute(builder: (context) => CreateShop()));
} else if (profileList[index]["screenRoute"] == "my-shop") {
  shopController.openMyShop();
}
```

---

### 3. Enhanced Debugging ✅

Added extensive debug logging throughout the shop creation flow:

**Village Selection:**
```dart
void selectVillage(VillageModel village) {
  print('📍 Village selected: ${village.toString()}');
  selectedVillage.value = village;
  villageError.value = '';
  Get.back();
}
```

**Category Selection:**
```dart
void selectCategory(CategoryModel category) {
  print('📁 Category selected: id=${category.id}, name=${category.name}');
  selectedCategory.value = category;
  categoryError.value = '';
  Get.back();
}
```

**Shop Creation:**
```dart
print('🏪 Creating shop with:');
print('  - Shop Name: ${shopNameController.text.trim()}');
print('  - Village ID: ${selectedVillage.value?.id}');
print('  - Category ID: ${selectedCategory.value?.id}');
print('  - Profile Image: $profileImageUrl');
print('  - Cover Image: $coverImageUrl');
```

**API Responses:**
- Villages: `📍 Village item from API: {...}`
- Categories: `📁 Category item from API: {...}`
- Image Upload: `📤 Upload response: {...}`

---

## User Flow

### First Time User (No Shop)
1. User opens **My Profile**
2. Controller checks for shops → finds none
3. Profile shows **"Create Your Shop"** button
4. User taps → navigates to Create Shop screen
5. User fills form and creates shop
6. Success! Controller updates `hasShop = true`
7. User returns to profile
8. Profile now shows **"My Shop"** button

### Existing Shop Owner
1. User opens **My Profile**
2. Controller checks for shops → finds shop(s)
3. Profile shows **"My Shop"** button
4. User taps → shows "Coming Soon" message
   - *In future: Navigate to shop dashboard*

---

## API Endpoints Used

### Check User Shops
```
GET /shop/my-shops
Authorization: Bearer {token}

Response:
[
  {
    "_id": "shop123",
    "shopName": "My Amazing Shop",
    "villageId": "village456",
    "categoryId": "category789",
    ...
  }
]
```

### Upload Image
```
POST /media-upload/mediaFiles/images
Content-Type: multipart/form-data

Request:
file: <image_file>

Response:
{
  "url": "https://cdn.example.com/images/abc123.jpg"
}
```

### Create Shop
```
POST /shop
Authorization: Bearer {token}
Content-Type: application/json

Request:
{
  "shopName": "My Shop",
  "villageId": "village123",
  "categoryId": "category456",
  "profileImage": "https://...",
  "coverImage": "https://...",
  "description": "Shop description"
}

Response:
{
  "_id": "shop123",
  "shopName": "My Shop",
  ...
}
```

---

## Future Enhancements

### 1. Shop Dashboard Screen
Create a dedicated shop dashboard showing:
- Shop details
- Products
- Orders
- Analytics
- Settings

### 2. Multiple Shops Support
- Show list of all user's shops
- Allow switching between shops
- Shop selector dropdown

### 3. Shop Management
- Edit shop details
- Update images
- Change category/location
- Deactivate/delete shop

### 4. Shop Analytics
- View count
- Product performance
- Sales analytics
- Customer insights

---

## Testing Checklist

- [x] User with no shop sees "Create Your Shop"
- [x] User with shop sees "My Shop"
- [x] Shop creation updates button immediately
- [x] Image upload error handling works
- [x] Null checks prevent crashes
- [ ] Navigate to shop dashboard (pending implementation)
- [ ] Multiple shops display (pending backend support)

---

## Files Modified

1. `lib/Controllers/Shop/shop_controller.dart`
   - Added `hasShop` and `isCheckingShop` observables
   - Added `checkUserHasShop()` method
   - Added `openMyShop()` method
   - Updated `onInit()` to check shop status
   - Updated `createShop()` to refresh shop status after creation
   - Enhanced validation and debugging

2. `lib/View/Screens/MyProfile/myProfile.dart`
   - Added `ShopController` initialization
   - Changed static `profileList` to dynamic `getProfileList()`
   - Wrapped ListView in `Obx` for reactivity
   - Added route handling for "my-shop"

3. `lib/Services/uploadMediaService.dart`
   - Added null checks for response data
   - Added type checking for response
   - Added specific error messages
   - Enhanced error handling

---

## Notes

- The "My Shop" button currently shows a "Coming Soon" message
- Shop dashboard screen needs to be implemented
- Backend should support `/shop/my-shops` endpoint
- Image upload endpoint must return `{ "url": "..." }` format















