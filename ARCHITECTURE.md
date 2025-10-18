# Flutter GetX Architecture - Signup Flow

## 📁 Project Structure

```
lib/
├── Constants/
│   ├── api_constants.dart         # API endpoints and base URLs
│   └── colors.dart                # App colors
│
├── Models/
│   └── Auth/
│       ├── signup_request.dart    # Signup request model
│       ├── signup_response.dart   # Signup response model
│       └── user_model.dart        # User data model
│
├── Data/
│   └── Services/
│       └── auth_data_service.dart # API calls layer (Dio)
│
├── Services/
│   └── auth_service.dart          # Business logic layer
│
├── Controllers/
│   └── Auth/
│       └── signup_controller.dart # GetX controller (State management)
│
├── View/
│   ├── Screens/
│   │   └── authModule/
│   │       └── SignupScreen/
│   │           └── signupScreen.dart
│   └── Widgets/
│
├── Routes/
│   └── app_routes.dart            # App routing configuration
│
└── main.dart                      # App entry point
```

## 🏗️ Architecture Layers

### 1. **UI Layer** (View)
- **Location**: `lib/View/`
- **Responsibility**: Display data and handle user interactions
- **Example**: `signupScreen.dart`
- Uses GetX controller for state management
- Pure UI code, no business logic

### 2. **Controller Layer** (GetX Controllers)
- **Location**: `lib/Controllers/`
- **Responsibility**: Manage UI state and coordinate with services
- **Example**: `signup_controller.dart`
- Contains observable state variables (`.obs`)
- Handles user actions and validation
- Calls the service layer for business logic

### 3. **Service Layer** (Business Logic)
- **Location**: `lib/Services/`
- **Responsibility**: Business rules, data transformation, local storage
- **Example**: `auth_service.dart`
- Processes data from data layer
- Handles local storage (SharedPreferences)
- Contains reusable business logic

### 4. **Data Service Layer** (API Calls)
- **Location**: `lib/Data/Services/`
- **Responsibility**: Direct API communication
- **Example**: `auth_data_service.dart`
- Uses Dio for HTTP requests
- Handles API errors
- Returns raw API responses

### 5. **Models Layer**
- **Location**: `lib/Models/`
- **Responsibility**: Data structures
- Request models (for API calls)
- Response models (from API)
- Domain models (app entities)

## 🔄 Data Flow

```
User Action (UI)
    ↓
Controller (GetX)
    ↓
Service (Business Logic)
    ↓
Data Service (API Call)
    ↓
Backend API
    ↓
Response flows back up
```

## 📝 Signup Flow Example

### 1. User fills form and clicks "Sign Up"
```dart
// signupScreen.dart
CustomButton(
  title: "Sign Up",
  onTap: () => controller.signup(),
)
```

### 2. Controller validates and calls service
```dart
// signup_controller.dart
Future<void> signup() async {
  if (!validateFields()) return;
  
  isLoading.value = true;
  
  final result = await _authService.signup(
    email: emailController.text.trim(),
    password: passwordController.text,
  );
  
  if (result['success'] == true) {
    Get.toNamed('/verification');
  }
}
```

### 3. Service creates request and calls data service
```dart
// auth_service.dart
Future<Map<String, dynamic>> signup({
  required String email,
  required String password,
}) async {
  final request = SignupRequest(
    email: email,
    password: password,
  );
  
  final result = await _authDataService.signup(request);
  
  if (result['success'] == true) {
    await _saveEmailForVerification(email);
  }
  
  return result;
}
```

### 4. Data service makes API call
```dart
// auth_data_service.dart
Future<Map<String, dynamic>> signup(SignupRequest request) async {
  try {
    final response = await _dio.post(
      ApiConstants.signup,
      data: request.toJson(),
    );
    
    if (response.statusCode == 200 || response.statusCode == 201) {
      return {
        'success': true,
        'data': response.data,
        'message': 'Signup successful',
      };
    }
  } on DioException catch (e) {
    return _handleDioError(e);
  }
}
```

## 🔧 Configuration

### Update API Base URL

Edit `lib/Constants/api_constants.dart`:

```dart
class ApiConstants {
  // For local development
  static const String baseUrl = 'http://localhost:3101';
  
  // For Android emulator (localhost = 10.0.2.2)
  // static const String baseUrl = 'http://10.0.2.2:3101';
  
  // For iOS simulator (localhost works)
  // static const String baseUrl = 'http://localhost:3101';
  
  // For physical device (use computer's IP)
  // static const String baseUrl = 'http://192.168.1.100:3101';
  
  // For production
  // static const String baseUrl = 'https://your-api.com';
}
```

## 🎯 GetX Features Used

### 1. State Management
```dart
// Observable variables
final isLoading = false.obs;
final emailError = ''.obs;

// Access in UI with Obx
Obx(() => controller.isLoading.value 
  ? CircularProgressIndicator()
  : CustomButton()
)
```

### 2. Navigation
```dart
// Named routes
Get.toNamed('/verification', arguments: {'email': email});

// Simple navigation
Get.to(() => VerificationScreen());

// Go back
Get.back();
```

### 3. Snackbar
```dart
Get.snackbar(
  'Success',
  'Account created successfully!',
  snackPosition: SnackPosition.BOTTOM,
  backgroundColor: Colors.green,
);
```

### 4. Dependency Injection
```dart
// Initialize globally (main.dart)
Get.put(AppController());

// Initialize in screen
final controller = Get.put(SignupController());

// Access existing
final controller = Get.find<SignupController>();
```

## 🧪 Testing the Signup Flow

### 1. Start Backend Server
```bash
cd SAKRO-Nestjs-Apis
npm install
npm run start:dev
```

Backend will run on `http://localhost:3101`

### 2. Update Flutter API URL

For **Android Emulator**:
```dart
static const String baseUrl = 'http://10.0.2.2:3101';
```

For **iOS Simulator** or **Physical Device on same network**:
```dart
static const String baseUrl = 'http://192.168.1.X:3101'; // Your computer's IP
```

### 3. Run Flutter App
```bash
cd cloth_shop_flutter
flutter pub get
flutter run
```

### 4. Test Signup
- Fill in name: "John Doe"
- Fill in email: "john@example.com"
- Fill in password: "Password@123" (must meet all requirements)
- Check terms & conditions
- Click "Sign Up"
- OTP will be sent to email
- Navigate to verification screen

## 📋 Password Requirements

The backend requires:
- Minimum 8 characters
- At least 1 uppercase letter
- At least 1 lowercase letter
- At least 1 digit
- At least 1 special character

## 🔐 API Response Format

### Success Response
```json
{
  "_id": "user_id_here",
  "email": "john@example.com",
  "isEmailVerified": false,
  "createdAt": "2025-09-30T10:00:00.000Z"
}
```

### Error Response
```json
{
  "message": "User already exists with this email"
}
```

## 🎨 Benefits of This Architecture

1. **Separation of Concerns**: Each layer has a specific responsibility
2. **Testability**: Easy to unit test each layer independently
3. **Maintainability**: Clear structure makes it easy to find and update code
4. **Scalability**: Easy to add new features following the same pattern
5. **Reusability**: Services and data services can be reused across controllers
6. **Type Safety**: Models ensure type-safe data handling
7. **Error Handling**: Centralized error handling in data service layer

## 📚 Adding More Features

To add login, follow the same pattern:

1. Create models: `LoginRequest`, `LoginResponse`
2. Add method in `AuthDataService`: `login()`
3. Add method in `AuthService`: `login()`
4. Create `LoginController` extending `GetxController`
5. Update UI to use the controller
6. Add route in `app_routes.dart`

This architecture scales well for any feature! 🚀
