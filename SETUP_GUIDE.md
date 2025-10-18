# 🚀 Quick Setup Guide - Signup Flow

## Prerequisites

- Flutter SDK installed
- Backend server (NestJS) running
- Android/iOS Simulator or Physical Device

## 📦 Step 1: Install Dependencies

```bash
cd cloth_shop_flutter
flutter pub get
```

## ⚙️ Step 2: Configure API URL

Open `lib/Constants/api_constants.dart` and set the correct base URL:

### For Android Emulator:
```dart
static const String baseUrl = 'http://10.0.2.2:3101';
```

### For iOS Simulator:
```dart
static const String baseUrl = 'http://localhost:3101';
```

### For Physical Device (same WiFi network):
```dart
static const String baseUrl = 'http://YOUR_COMPUTER_IP:3101';
```
To find your IP:
- **Mac/Linux**: `ifconfig | grep inet`
- **Windows**: `ipconfig`

## 🖥️ Step 3: Start Backend Server

```bash
cd ../SAKRO-Nestjs-Apis
npm install
npm run start:dev
```

Backend will run on: `http://localhost:3101`

Swagger docs available at: `http://localhost:3101/swagger`

## 📱 Step 4: Run Flutter App

```bash
cd ../cloth_shop_flutter
flutter run
```

Or select your device in VS Code/Android Studio and press F5.

## ✅ Step 5: Test Signup

1. Navigate to Signup Screen
2. Fill in the form:
   - **Name**: John Doe
   - **Email**: john@example.com
   - **Password**: Password@123
3. Check "I agree with terms & conditions"
4. Click "Sign Up"

### Expected Result:
- Success message appears
- OTP sent to email (check backend logs)
- Navigate to verification screen

## 🔍 Troubleshooting

### Issue: "Connection refused" or "Network error"

**Solution**: Check your API URL configuration

- For emulator: Use `10.0.2.2` instead of `localhost`
- For physical device: Use computer's local IP address
- Ensure backend is running on port 3101
- Check firewall settings

### Issue: "User already exists"

**Solution**: Email is already registered. Try a different email or delete from database.

### Issue: Password validation errors

**Solution**: Password must have:
- Minimum 8 characters
- 1 uppercase letter (A-Z)
- 1 lowercase letter (a-z)
- 1 digit (0-9)
- 1 special character (!@#$%^&*...)

Example valid password: `Password@123`

## 📊 Project Structure

```
cloth_shop_flutter/
├── lib/
│   ├── Constants/          # API URLs, app constants
│   ├── Controllers/        # GetX controllers (state management)
│   ├── Data/Services/      # API calls layer
│   ├── Models/            # Data models
│   ├── Routes/            # App routing
│   ├── Services/          # Business logic
│   └── View/              # UI screens & widgets
├── ARCHITECTURE.md         # Detailed architecture docs
└── SETUP_GUIDE.md         # This file
```

## 🎯 Key Files

- `lib/Constants/api_constants.dart` - Update API base URL here
- `lib/Controllers/Auth/signup_controller.dart` - Signup logic
- `lib/View/Screens/authModule/SignupScreen/signupScreen.dart` - Signup UI
- `lib/main.dart` - App entry point

## 📚 Next Steps

After testing signup:

1. **Implement OTP Verification**
   - Create verification controller
   - Add verify OTP API call
   - Update verification screen

2. **Implement Login**
   - Create login controller
   - Add login API call
   - Update login screen

3. **Add Token Management**
   - Store JWT token after login
   - Add token refresh logic
   - Implement auto-login

4. **Add Forgot Password Flow**

For detailed architecture information, see [ARCHITECTURE.md](./ARCHITECTURE.md)

## 🐛 Debug Mode

To see detailed API logs, check console output:

```
[DIO] Request: POST /auth/signup
[DIO] Response: {...}
[AuthDataService] Signup response: {...}
[SignupController] Success: {...}
```

## 📞 Support

For issues or questions:
1. Check [ARCHITECTURE.md](./ARCHITECTURE.md) for architecture details
2. Review backend API docs at `http://localhost:3101/swagger`
3. Check console logs for detailed error messages
