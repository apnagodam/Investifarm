# SBT Summary Screen Usage Guide

## 🎯 Overview
The `SbtSummaryScreen` is a dedicated screen to display detailed SBT (Specific Business Type) summaries with filtering by type.

## 📚 Constructor Parameters

```dart
SbtSummaryScreen({
  required String type,        // The SBT type to filter and display
  bool isTradeWallet = true,   // Whether it's for trade wallet (true) or warehouse wallet (false)
})
```

## 🚀 Usage Examples

### 1. **Navigation from DataTable (Already Implemented)**
```dart
// In your DataTable onTap (already added to wallet_screen.dart)
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => SbtSummaryScreen(
      type: element.type.toString(),  // e.g., "sbt", "entryload", "exitload"
      isTradeWallet: isTradeWallet,   // true for trade, false for warehouse
    ),
  ),
);
```

### 2. **Direct Navigation Examples**
```dart
// Navigate to SBT summary for Trade wallet
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => SbtSummaryScreen(
      type: "sbt",
      isTradeWallet: true,
    ),
  ),
);

// Navigate to Entry Load summary for Warehouse wallet
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => SbtSummaryScreen(
      type: "entryload",
      isTradeWallet: false,
    ),
  ),
);

// Navigate to Mandi Tax summary
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => SbtSummaryScreen(
      type: "manditax",
      isTradeWallet: true,
    ),
  ),
);
```

### 3. **Supported SBT Types**
- `"sbt"` - SBT transactions
- `"entryload"` - Entry Load transactions  
- `"exitload"` - Exit Load transactions
- `"manditax"` - Mandi Tax transactions
- `"wsa"` - WSA transactions
- Any custom type string

## 🎨 Features

### **1. Smart Filtering**
- Automatically filters data by the specified `type`
- Case-insensitive matching
- Shows only relevant entries

### **2. Responsive UI**
- Color coding based on wallet type (Trade = primary color, Warehouse = brown)
- Summary statistics (total amount, entry count)
- Loading, error, and empty states

### **3. Interactive Elements**
- Pull-to-refresh functionality
- Sort options (amount, date)
- Detailed view for each entry
- Entry details dialog

### **4. Data Display**
- Card-based layout for easy reading
- Summary header with totals
- Individual entry cards with key details
- "View Details" button for complete information

## 📱 Screen Structure

```
┌─────────────────────────────┐
│ App Bar with Refresh Button │
├─────────────────────────────┤
│ Colored Header with Stats   │
│ • SBT Type                  │
│ • Total Amount & Count      │
├─────────────────────────────┤
│ Filter/Sort Options         │
├─────────────────────────────┤
│ Entry Cards List            │
│ • Entry #1                  │
│ • Entry #2                  │
│ • ...                       │
└─────────────────────────────┘
```

## 🔧 Customization

### **Change Colors**
The screen automatically uses appropriate colors based on `isTradeWallet`:
- `true` → `Theme.primaryColor` (green/blue)
- `false` → `Colors.brown.shade600`

### **Add More Types**
To add support for new SBT types, update the `_formatType()` method:

```dart
String _formatType(String type) {
  switch (type.toLowerCase()) {
    case 'your_new_type':
      return 'Your New Type Display Name';
    // ... existing cases
    default:
      return type.toUpperCase();
  }
}
```

## 🎯 Integration Points

1. **From DataTable**: Already integrated via "summary" link
2. **From Menu**: Add to navigation drawer or bottom nav
3. **From Dashboard**: Add quick access buttons
4. **From Search**: Filter results by type

## ✨ Example Integration in Main App

```dart
// Add to your main navigation
ListTile(
  leading: Icon(Icons.account_balance_wallet),
  title: Text('SBT Summary'),
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => SbtSummaryScreen(
        type: "sbt",
        isTradeWallet: true,
      ),
    ),
  ),
),
```

The screen is now fully integrated and ready to use! 🎉