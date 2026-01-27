# 🏆 Live Gold Price API Integration Guide

## ✅ Integration Complete!

Your Flutter Gold Scheme app now fetches **REAL LIVE** gold prices using the **GoldPriceZ API**.

---

## 📊 What's Integrated

### 1. **API Provider: GoldPriceZ**
- **URL**: `https://goldpricez.com/api/rates/currency/inr/measure/gram`
- **API Key**: `0972e1b06fe84dad07a29f4823e3a3690972e1b0`
- **Currency**: INR (Indian Rupees)
- **Update Frequency**: Real-time (cached for 5 minutes)
- **Data Format**: Returns gold price per gram in INR

### 2. **Response Format**
```json
{
  "gram_in_inr": 7050.50,
  "kg_in_inr": 7050500.00,
  "tola-india_in_inr": 2643.94
}
```

---

## 🚀 How It Works

### **Automatic Features**

1. **Smart Caching**
   - Fetches live data from API
   - Caches results for 5 minutes
   - Reduces API calls and improves performance
   - Works offline with stale cache

2. **Error Handling**
   - API timeout protection (10 seconds max)
   - Automatic fallback to cached data
   - Graceful degradation with default rates
   - Clear error messages for debugging

3. **Price Calculations**
   - **24K Gold**: Direct from API (99.9% pure)
   - **22K Gold**: Calculated as 91.67% of 24K (22/24 purity)
   - Both rates updated simultaneously

4. **Demo Mode Toggle**
   - Set `isDemoMode = false` in `lib/config/store_config.dart` to use live API
   - Set `isDemoMode = true` to use mock data (no API calls)

---

## 🔧 Configuration

### Current Settings (in `lib/config/store_config.dart`)

```dart
// Demo Mode: Change to false to enable live API
static const bool isDemoMode = true;

// GoldPriceZ API Configuration
static const String goldRateApiUrl = 
    "https://goldpricez.com/api/rates/currency/inr/measure/gram";
static const String goldRateApiKey = 
    "0972e1b06fe84dad07a29f4823e3a3690972e1b0";
```

### To Enable Live Prices

1. Open `lib/config/store_config.dart`
2. Find line with `isDemoMode`
3. Change from `true` to `false`:
   ```dart
   static const bool isDemoMode = false; // ✅ Enable Live API
   ```
4. Save and restart your app

---

## 📱 Where Gold Prices Appear

The live gold rates are automatically displayed in:

1. **`LiveGoldRateCard`** widget
   - Shows live 24K rate with chart
   - Updates every 5 minutes
   - Displays trend and percentage change

2. **`GoldRateCard`** widget
   - Simple header display
   - Shows current rate with change indicator

3. **All Scheme Calculations**
   - Scheme pricing uses live rates
   - Installation amounts auto-update
   - Maturity values calculated accurately

---

## 🎯 API Rate Limits

**GoldPriceZ Free Tier**:
- **Requests**: 30-60 per hour (~44,640/month)
- **Our Usage**: ~12 requests/hour (5-min cache)
- **Safety Margin**: ✅ Well within limits

The 5-minute cache ensures you'll never exceed the free tier limits.

---

## 🔍 Testing the Integration

### Method 1: Run the App

```bash
# Navigate to project directory
cd "c:\a work projects\Flutter_Gold_Scheme"

# Set demo mode to false in store_config.dart first!

# Run the app
flutter run
```

### Method 2: Test API Manually

You can test the API directly using PowerShell:

```powershell
$headers = @{
    "X-API-KEY" = "0972e1b06fe84dad07a29f4823e3a3690972e1b0"
    "Accept" = "application/json"
}

$response = Invoke-RestMethod -Uri "https://goldpricez.com/api/rates/currency/inr/measure/gram" -Headers $headers
$response | ConvertTo-Json
```

### Method 3: Check Debug Console

When running the app, look for these console messages:

```
✅ Returning cached gold rate (age: 2 min)
🌐 Fetching live gold rate from GoldPriceZ API...
✅ Live gold rate fetched successfully: ₹7050.50/g
```

---

## 🛡️ Error Handling & Fallbacks

The service has 3 levels of fallback:

1. **Primary**: Fresh API data (< 5 minutes old)
2. **Secondary**: Cached data (even if expired)
3. **Tertiary**: Default fallback rates (₹7535/g for 24K)

### Error Messages You Might See

| Message | Meaning | Action |
|---------|---------|--------|
| `Invalid API key` | API key incorrect | Check `store_config.dart` |
| `Rate limit exceeded` | Too many requests | Wait a few minutes |
| `API request timeout` | Network slow/offline | Check internet connection |
| `📦 Returning stale cached data` | Using old cache | Normal during offline |

---

## 📈 Cache Strategy

### Why Cache?

- **Performance**: Instant load times
- **Reliability**: Works offline
- **Cost**: Reduces API calls
- **UX**: Smooth experience

### Cache Details

- **Duration**: 5 minutes
- **Storage**: SharedPreferences (local)
- **Format**: JSON
- **Auto-refresh**: Yes (on app restart or cache expiry)

---

## 🔄 Updating to Live Mode

### Step-by-Step Guide

1. **Open Config File**
   ```
   lib/config/store_config.dart
   ```

2. **Find Demo Mode Setting** (line 43)
   ```dart
   static const bool isDemoMode = true;
   ```

3. **Change to Live Mode**
   ```dart
   static const bool isDemoMode = false;
   ```

4. **Save File** (Ctrl + S)

5. **Hot Restart App**
   - VS Code: Press `Ctrl + Shift + F5`
   - Android Studio: Click ⟳ icon
   - Terminal: Press `R` in flutter run

6. **Verify** - Check console for:
   ```
   🌐 Fetching live gold rate from GoldPriceZ API...
   ✅ Live gold rate fetched successfully: ₹XXXX.XX/g
   ```

---

## 🎨 UI Indicators

### Live Status Badge

The `LiveGoldRateCard` shows a green pulsing dot with "LIVE 24K" when displaying real API data.

### Timestamp

Shows last update time: `Upd. 14:35`

### Trend Indicator

- 🟢 **Green Arrow Up**: Price increased
- 🔴 **Red Arrow Down**: Price decreased
- **Percentage**: Change from previous rate

---

## 📚 Code Structure

### Key Files Modified

1. **`lib/config/store_config.dart`**
   - Added GoldPriceZ API URL and key
   - Comments explain API response format

2. **`lib/core/services/gold_rate_service.dart`**
   - Rewritten for GoldPriceZ API
   - Added caching with SharedPreferences
   - Enhanced error handling
   - Added `isLive` flag to track data freshness

### Service Methods

```dart
// Main method - called by UI
fetchCurrentRate() → Future<GoldRate>

// Private methods
_fetchFromGoldPriceZ() → Future<GoldRate>  // API call
_getCachedRate() → Future<GoldRate?>       // Fresh cache
_getStaleCache() → Future<GoldRate?>       // Expired cache
_cacheRate(GoldRate) → Future<void>        // Save cache
_generateDemoRate() → GoldRate             // Mock data
_getFallbackRate() → GoldRate              // Default rates
```

---

## 🧪 Debugging Tips

### Enable Debug Prints

The service already includes debug prints. Watch console for:

```
✅ Returning cached gold rate (age: 3 min)
🌐 Fetching live gold rate from GoldPriceZ API...
✅ Live gold rate fetched successfully: ₹7050.50/g
⚠️ Error fetching gold rate: [error details]
📦 Returning stale cached data
🔄 Using fallback rates
```

### Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| Always showing demo data | Set `isDemoMode = false` |
| API key error | Verify key in `store_config.dart` |
| No data loading | Check internet connection |
| Stale data shown | Clear app data/cache |

---

## 🌟 Future Enhancements

Potential improvements you can add:

1. **Historical Data**
   - GoldPriceZ may offer historical API
   - Replace simulated history with real data

2. **Price Alerts**
   - Notify users when price crosses threshold
   - Use background services

3. **Multiple Cities**
   - Add local jeweler markups
   - City-specific pricing

4. **Chart Enhancements**
   - Real historical trends
   - Volume indicators
   - Comparison with other metals

---

## 📞 Support

### API Support
- **Email**: goldpricekg@gmail.com
- **Website**: https://goldpricez.com

### API Terms
Your key is currently **FREE**. Complete the requirements in API Terms & Conditions to keep it active.

---

## ✨ Summary

### What You Get

✅ **Real live gold prices** in INR  
✅ **5-minute caching** for performance  
✅ **Offline support** with stale cache  
✅ **Auto-retry** on network errors  
✅ **22K & 24K** rates calculated  
✅ **Demo mode** for testing  
✅ **Rate limiting** protection  
✅ **Beautiful UI** with live indicators  

### To Go Live

1. Set `isDemoMode = false` in `store_config.dart`
2. Hot restart your app
3. Verify console shows API fetch messages
4. Done! 🎉

---

**Last Updated**: January 10, 2026  
**API Version**: GoldPriceZ v1  
**Flutter Project**: Flutter Gold Scheme
