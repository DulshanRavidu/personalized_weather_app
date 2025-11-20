# 🌤️ Personalized Weather App

A beautiful Flutter application that derives weather information based on your student index number. The app calculates geographic coordinates from your student index and fetches real-time weather data from the Open-Meteo API.

## ✨ Features

- **Student Index Input**: Enter your student index (e.g., 224080v) to derive coordinates
- **Automatic Coordinate Calculation**: Converts student index to latitude/longitude
- **Real-time Weather Data**: Fetches current weather from Open-Meteo API (no API key required)
- **Beautiful Modern UI**: 
  - Gradient backgrounds that adapt to weather conditions
  - Weather-specific icons and colors
  - Card-based design with smooth animations
- **Offline Support**: Caches last successful weather data using local storage
- **Error Handling**: Friendly error messages with fallback to cached data
- **Request URL Display**: Shows the exact API request URL for verification
- **Loading States**: Visual feedback during data fetching

## 📋 Requirements

- Flutter SDK (3.10.0 or higher)
- Dart SDK
- Internet connection (for fetching weather data)
- Android/iOS/Web/Desktop device or emulator

## 🚀 Installation

1. **Clone the repository** (or navigate to the project directory):
   ```bash
   cd personalized_weather_app
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

## 📱 How to Use

1. **Enter Student Index**: 
   - The app comes pre-filled with "224080v" as an example
   - You can modify it to your own student index
   - Coordinates are calculated automatically as you type

2. **View Coordinates**:
   - The calculated latitude and longitude are displayed below the input field
   - Format: `XX.XX°N, XX.XX°E`

3. **Fetch Weather**:
   - Click the "Fetch Weather" button
   - The app will call the Open-Meteo API with your coordinates
   - A loading indicator appears during the fetch

4. **View Weather Data**:
   - **Temperature**: Displayed in Celsius (°C)
   - **Wind Speed**: Shown in kilometers per hour (km/h)
   - **Weather Code**: Raw weather code from the API
   - **Last Updated**: Timestamp of when the data was fetched

5. **Offline Mode**:
   - If the API call fails or you're offline, cached data is automatically displayed
   - A "(Cached)" tag indicates when cached data is being shown

## 🔧 Technical Details

### Coordinate Derivation Algorithm

The app derives geographic coordinates from the student index using the following formula:

```
firstTwo = int(index[0..1])    // First two digits
nextTwo = int(index[2..3])     // Next two digits
latitude = 5 + (firstTwo / 10.0)   // Range: 5.0 to 15.9
longitude = 79 + (nextTwo / 10.0)  // Range: 79.0 to 89.9
```

**Example**: For index "224080v"
- `firstTwo = 22` → `latitude = 5 + (22/10) = 7.20°N`
- `nextTwo = 40` → `longitude = 79 + (40/10) = 83.00°E`

### API Information

- **Weather API**: [Open-Meteo](https://open-meteo.com/)
- **Endpoint**: `https://api.open-meteo.com/v1/forecast`
- **Parameters**: 
  - `latitude`: Calculated from student index
  - `longitude`: Calculated from student index
  - `current_weather`: `true`
- **No API Key Required**: Open-Meteo is free and doesn't require authentication

### Weather Code Mapping

The app displays weather codes with appropriate icons:
- `0`: Clear sky ☀️
- `1-3`: Partly cloudy ⛅
- `45-48`: Foggy 🌫️
- `51-67`: Rainy 🌧️
- `71-77`: Snowy ❄️
- `80-82`: Heavy rain 🌦️
- `95-99`: Thunderstorm ⛈️

### Caching

- Uses `shared_preferences` package for local storage
- Caches the last successful weather fetch
- Automatically loads cached data on app startup
- Falls back to cached data if API call fails

## 📦 Dependencies

- `flutter`: SDK
- `http: ^1.2.0`: For API calls
- `shared_preferences: ^2.2.2`: For local caching
- `cupertino_icons: ^1.0.8`: iOS-style icons

## 🎨 UI Features

- **Adaptive Backgrounds**: Gradient colors change based on weather conditions
- **Weather Icons**: Large, color-coded icons representing current weather
- **Card Design**: Modern card-based layout with elevation and rounded corners
- **Responsive Layout**: Works on various screen sizes
- **Visual Feedback**: Loading indicators, error messages, and success states

## 🏗️ Project Structure

```
lib/
├── main.dart              # Main app UI and state management
└── weather_service.dart   # Weather API service and coordinate calculator
```

## 🐛 Troubleshooting

**Issue**: API call fails
- **Solution**: Check your internet connection. The app will automatically show cached data if available.

**Issue**: Invalid coordinates
- **Solution**: Ensure your student index is at least 4 characters long and starts with numeric digits.

**Issue**: No cached data on first run
- **Solution**: This is normal. Fetch weather data once while online to enable offline caching.

## 📝 Notes

- The app requires at least 4 numeric characters at the start of the student index
- Weather data is fetched in real-time when online
- Cached data persists across app restarts
- The request URL is displayed for debugging and verification purposes

## 🔄 Future Enhancements

Potential improvements:
- Weather forecast (7-day forecast)
- Location-based weather (using device GPS)
- Weather history tracking
- Multiple location support
- Weather alerts and notifications

## 📄 License

This project is created for educational purposes.

## 👨‍💻 Author

Created as a Flutter project demonstrating:
- API integration
- Local storage/caching
- State management
- Modern UI design
- Error handling

---

**Enjoy checking the weather! 🌈**
