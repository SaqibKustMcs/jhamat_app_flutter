# 📂 Complete File Structure - GetX Architecture

## 🌳 Directory Tree

```
cloth_shop_flutter/
│
├── 📄 ARCHITECTURE.md              # Detailed architecture documentation
├── 📄 SETUP_GUIDE.md               # Quick setup instructions
├── 📄 FILE_STRUCTURE.md            # This file
│
├── lib/
│   │
│   ├── 📁 Constants/
│   │   ├── 🆕 api_constants.dart         # ⭐ API URLs & endpoints
│   │   └── colors.dart                   # App color definitions
│   │
│   ├── 📁 Models/
│   │   └── 📁 Auth/
│   │       ├── 🆕 signup_request.dart     # ⭐ Signup request model
│   │       ├── 🆕 signup_response.dart    # ⭐ Signup response model
│   │       └── 🆕 user_model.dart         # ⭐ User data model
│   │
│   ├── 📁 Data/
│   │   └── 📁 Services/
│   │       └── 🆕 auth_data_service.dart  # ⭐ API calls with Dio
│   │
│   ├── 📁 Services/
│   │   ├── 🆕 auth_service.dart           # ⭐ Auth business logic
│   │   ├── apiService.dart               # Legacy API service
│   │   ├── dataService.dart              # Legacy data service
│   │   ├── sharedPrefs.dart              # Shared preferences helper
│   │   └── utilServices.dart             # Utility functions
│   │
│   ├── 📁 Controllers/
│   │   ├── 📁 Auth/
│   │   │   └── 🆕 signup_controller.dart  # ⭐ Signup GetX controller
│   │   └── appControllers.dart           # App-level controllers
│   │
│   ├── 📁 Routes/
│   │   └── 🆕 app_routes.dart             # ⭐ Centralized routing
│   │
│   ├── 📁 View/
│   │   ├── 📁 Screens/
│   │   │   ├── 📁 authModule/
│   │   │   │   ├── 📁 SignupScreen/
│   │   │   │   │   └── 🔄 signupScreen.dart  # ⭐ Updated with GetX
│   │   │   │   ├── 📁 LoginScreen/
│   │   │   │   │   └── loginScreen.dart
│   │   │   │   ├── 📁 Verification/
│   │   │   │   │   └── verification.dart
│   │   │   │   └── 📁 ForgotPasswordEmail/
│   │   │   │       └── forgotPasswordEmail.dart
│   │   │   │
│   │   │   ├── 📁 HomeScreen/
│   │   │   ├── 📁 SplashScreen/
│   │   │   └── ... (other screens)
│   │   │
│   │   └── 📁 Widgets/
│   │       ├── bottomNavBar.dart
│   │       ├── commonWidgets.dart
│   │       ├── inputFields.dart
│   │       └── ... (other widgets)
│   │
│   └── 🔄 main.dart                       # ⭐ Updated with routes & init
│
├── assets/
│   ├── images/                           # App images & icons
│   └── fonts/                            # Custom fonts
│
├── android/                              # Android native code
├── ios/                                  # iOS native code
├── pubspec.yaml                          # Dependencies
└── README.md                             # Project readme
```

## 🆕 New Files Created

### Core Architecture Files

| File | Purpose | Layer |
|------|---------|-------|
| `Constants/api_constants.dart` | API configuration | Config |
| `Models/Auth/signup_request.dart` | Request model | Model |
| `Models/Auth/signup_response.dart` | Response model | Model |
| `Models/Auth/user_model.dart` | User entity | Model |
| `Data/Services/auth_data_service.dart` | API calls | Data |
| `Services/auth_service.dart` | Business logic | Service |
| `Controllers/Auth/signup_controller.dart` | State management | Controller |
| `Routes/app_routes.dart` | Route definitions | Config |

### Updated Files

| File | Changes |
|------|---------|
| `View/Screens/authModule/SignupScreen/signupScreen.dart` | Converted to StatelessWidget, integrated GetX controller |
| `main.dart` | Added route configuration, controller initialization |

## 📊 Layer Breakdown

```
┌─────────────────────────────────────────────────────┐
│                    VIEW LAYER                        │
│  Files: signupScreen.dart, loginScreen.dart, etc.   │
│  Purpose: UI rendering, user interactions           │
└──────────────────────┬──────────────────────────────┘
                       │
                       ↓
┌─────────────────────────────────────────────────────┐
│                 CONTROLLER LAYER                     │
│  Files: signup_controller.dart                      │
│  Purpose: State management, validation              │
└──────────────────────┬──────────────────────────────┘
                       │
                       ↓
┌─────────────────────────────────────────────────────┐
│                  SERVICE LAYER                       │
│  Files: auth_service.dart                           │
│  Purpose: Business logic, data transformation       │
└──────────────────────┬──────────────────────────────┘
                       │
                       ↓
┌─────────────────────────────────────────────────────┐
│                DATA SERVICE LAYER                    │
│  Files: auth_data_service.dart                      │
│  Purpose: API communication, error handling         │
└──────────────────────┬──────────────────────────────┘
                       │
                       ↓
┌─────────────────────────────────────────────────────┐
│                   MODEL LAYER                        │
│  Files: signup_request.dart, signup_response.dart   │
│  Purpose: Data structures, serialization            │
└─────────────────────────────────────────────────────┘
```

## 🎯 File Responsibilities

### 1. Constants Layer
**Location**: `lib/Constants/`

```dart
api_constants.dart
├── Base URL configuration
├── API endpoint paths
├── HTTP headers
└── Environment-specific configs
```

### 2. Model Layer
**Location**: `lib/Models/Auth/`

```dart
Models/
├── signup_request.dart
│   ├── Data structure for signup API
│   └── toJson() serialization
│
├── signup_response.dart
│   ├── Data structure from API
│   ├── fromJson() deserialization
│   └── toJson() serialization
│
└── user_model.dart
    ├── User entity
    ├── fromJson() deserialization
    └── toJson() serialization
```

### 3. Data Service Layer
**Location**: `lib/Data/Services/`

```dart
auth_data_service.dart
├── Dio HTTP client setup
├── signup(SignupRequest) → API call
├── checkEmailExists(email) → API call
├── Error handling
└── Response parsing
```

### 4. Service Layer
**Location**: `lib/Services/`

```dart
auth_service.dart
├── signup(email, password) → business logic
├── checkEmailExists(email) → validation
├── saveEmailForVerification() → local storage
└── clearSavedEmail() → cleanup
```

### 5. Controller Layer
**Location**: `lib/Controllers/Auth/`

```dart
signup_controller.dart
├── Observable state (.obs)
│   ├── isLoading
│   ├── nameError
│   ├── emailError
│   └── passwordError
│
├── Text Controllers
│   ├── nameController
│   ├── emailController
│   └── passwordController
│
├── Validation
│   ├── validateFields()
│   ├── isValidEmail()
│   └── password regex checks
│
└── Actions
    ├── signup() → main action
    ├── clearErrors()
    └── toggleCheckbox()
```

### 6. View Layer
**Location**: `lib/View/Screens/authModule/SignupScreen/`

```dart
signupScreen.dart
├── StatelessWidget
├── Uses Get.put(SignupController())
├── Obx() for reactive UI
├── Input fields with validation
├── Loading states
└── Error display
```

### 7. Routes
**Location**: `lib/Routes/`

```dart
app_routes.dart
├── Route constants
│   ├── splash = '/'
│   ├── login = '/login'
│   ├── signup = '/signup'
│   └── verification = '/verification'
│
└── GetPage list
    └── All route configurations
```

## 🔍 Quick File Finder

Need to find something? Here's where to look:

| What | Where |
|------|-------|
| Change API URL | `Constants/api_constants.dart` |
| Add new API endpoint | `Constants/api_constants.dart` |
| Create new request model | `Models/Auth/xxx_request.dart` |
| Add new API call | `Data/Services/auth_data_service.dart` |
| Add business logic | `Services/auth_service.dart` |
| Create new controller | `Controllers/Auth/xxx_controller.dart` |
| Update UI | `View/Screens/authModule/` |
| Add new route | `Routes/app_routes.dart` |
| Initialize controllers | `main.dart` |

## 📦 Dependencies Used

### Core Packages
```yaml
get: ^4.7.2              # State management & routing
dio: ^5.9.0              # HTTP client
shared_preferences: ^2.5.3  # Local storage
```

### UI Packages
```yaml
flutter_svg: ^2.2.1      # SVG support
fluttertoast: ^9.0.0     # Toast messages
```

## 🚀 Quick Commands

```bash
# Get dependencies
flutter pub get

# Run app
flutter run

# Clean build
flutter clean && flutter pub get

# Check for issues
flutter analyze

# Run tests
flutter test
```

## 📖 Documentation Files

| File | Description |
|------|-------------|
| `ARCHITECTURE.md` | Complete architecture guide with examples |
| `SETUP_GUIDE.md` | Quick setup and troubleshooting |
| `FILE_STRUCTURE.md` | This file - directory structure |
| `../FLUTTER_GETX_IMPLEMENTATION_SUMMARY.md` | Implementation summary |

## 🎓 Learning Path

**New to this codebase?** Follow this order:

1. Read `SETUP_GUIDE.md` - Get the app running
2. Read `FILE_STRUCTURE.md` - Understand the structure (this file)
3. Read `ARCHITECTURE.md` - Deep dive into architecture
4. Read code in this order:
   - `Models/` - See data structures
   - `Data/Services/` - See API calls
   - `Services/` - See business logic
   - `Controllers/` - See state management
   - `View/Screens/` - See UI implementation

## 🔧 Adding a New Feature

To add a new feature (e.g., Login), create files in this order:

1. ✅ `Models/Auth/login_request.dart`
2. ✅ `Models/Auth/login_response.dart`
3. ✅ Add method in `Data/Services/auth_data_service.dart`
4. ✅ Add method in `Services/auth_service.dart`
5. ✅ Create `Controllers/Auth/login_controller.dart`
6. ✅ Update `View/Screens/authModule/LoginScreen/loginScreen.dart`
7. ✅ Add route in `Routes/app_routes.dart`

That's it! 🎉
