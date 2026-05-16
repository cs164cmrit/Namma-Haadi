# 🌿 Namma Haadi — Setup Instructions

## ⚡ Quick Setup (Do this FIRST)

### 1. Get a Google Maps API Key (FREE)
1. Go to: https://console.cloud.google.com/
2. Create a new project → "Namma Haadi"
3. Enable these APIs:
   - **Maps SDK for Android**
   - **Directions API** (optional)
4. Go to **Credentials** → Create API Key
5. Copy the key

### 2. Add your API Key
Open `android/app/src/main/AndroidManifest.xml`
Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual key:
```xml
<meta-data android:name="com.google.android.geo.API_KEY"
           android:value="AIzaSy...YOUR_KEY_HERE"/>
```

### 3. Connect your Android phone
- Enable **Developer Options** on phone:
  Settings → About Phone → Tap "Build Number" 7 times
- Enable **USB Debugging**:
  Settings → Developer Options → USB Debugging ✅
- Connect via USB → Accept prompt on phone

### 4. Run in VS Code
```bash
# Install dependencies
flutter pub get

# Check device is detected
flutter devices

# Run the app
flutter run
```

Or press **F5** in VS Code with your device selected.

---

## 📱 App Features

| Feature | Description |
|---------|-------------|
| 🗺️ Map View | See all community haadis overlaid on Google Maps |
| ✅ Green Lines | Dry & safe paths |
| 🟡 Dashed Yellow | Muddy - use with caution |
| 🔴 Red Dashed | Flooded - avoid completely |
| ➕ Draw Haadi | Tap map points OR GPS walk the route |
| 🔄 Update Status | One-tap status toggle on any path |
| ⚠️ Safety Alerts | Auto-warning when near flooded path |
| 🏆 Leaderboard | Top contributors in the village |

## 🎯 Demo Flow (for presentation)

1. **Open Map** → Show 4 pre-loaded haadis with color coding
2. **Tap a red path** → Show flooded alert + details
3. **Tap "Update Status"** → Change from Flooded → Dry
4. **Tap "Draw Haadi"** → Add a new path (tap 3 points on map)
5. **Switch to Haadis tab** → Show list with filters
6. **Switch to Heroes tab** → Show leaderboard

## 🏗️ Tech Stack

- **Flutter** — Cross-platform mobile
- **SQLite (sqflite)** — Local database, works offline
- **Google Maps Flutter** — Map + polyline overlays
- **Geolocator** — GPS location + permission handling
- **No Firebase needed** — Fully offline for demo!

## 📁 Project Structure
```
lib/
  main.dart              — App entry + theme
  models/
    haadi_path.dart      — Data models
  services/
    database_service.dart — SQLite CRUD + seeded demo data
    location_service.dart — GPS helpers
  screens/
    home_screen.dart     — Bottom nav shell
    map_screen.dart      — Main map with overlays
    paths_list_screen.dart — List + filter
    path_detail_screen.dart — Detail + status update
    add_path_screen.dart — Draw new path
    leaderboard_screen.dart — Hero rankings
```
