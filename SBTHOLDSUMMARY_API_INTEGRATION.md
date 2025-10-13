# SBT Hold Summary API Integration

## ✅ Implementation Summary

### **API Integration Points**

1. **Wallet Screen (wallet_screen.dart)**
   - **Dialog**: Uses `getHoldStatementList` API for basic summary table
   - **Purpose**: Shows quick overview of hold data types and amounts
   - **Navigation**: Links to detailed SBT Summary Screen

2. **SBT Summary Screen (sbt_summary_screen.dart)** 
   - **Primary API**: Uses `loadSbtHoldSummary` (sbtholdsummary API)
   - **Secondary API**: Uses `getHoldStatementList` for fallback data
   - **Purpose**: Shows detailed, filtered SBT data by type

### **API Endpoints Used**

```dart
// In WalletRepositoryImpl
1. getSbtHoldSummary → 'user_api/hold-data-summery' (sbtholdsummary API)
2. getSbtHoldStatement → 'user_api/hold-data-list' (statement list API)
```

### **Data Flow**

```
Wallet Screen Dialog:
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│ User clicks     │───▶│ getHoldStatement │───▶│ Display summary │
│ "Hold Summary"  │    │ List API         │    │ table in dialog │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                                │
                                ▼
                       ┌─────────────────┐
                       │ Click "summary" │
                       │ link in table   │
                       └─────────────────┘
                                │
                                ▼
SBT Summary Screen:
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│ Screen loads    │───▶│ loadSbtHold      │───▶│ Show filtered   │
│ with type param │    │ Summary API      │    │ detailed data   │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

### **Key Features**

#### **1. SBT Summary Screen API Usage**
- **Primary**: `sbtholdsummary` API via `loadSbtHoldSummary(walletType)`
- **Fallback**: Statement list API via `getHoldStatementList(walletType)`
- **Smart Data Selection**: Uses summary data if available, falls back to statement data

#### **2. Type-Based Filtering** 
- Filters data by `type` parameter (e.g., "sbt", "entryload", "exitload")
- Shows aggregated totals and individual entries
- Supports all SBT types: sbt, entryload, exitload, manditax, wsa

#### **3. Enhanced UI**
- Summary statistics from sbtholdsummary API
- Detailed entry cards with full information
- Loading states and error handling
- Pull-to-refresh functionality

### **Code Implementation**

#### **SBT Summary Screen Initialization**
```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final walletType = widget.isTradeWallet ? "1" : "2";
    // Uses sbtholdsummary API
    ref.read(walletProvider.notifier).loadSbtHoldSummary(walletType);
    // Uses statement list API for fallback
    ref.read(walletProvider.notifier).getHoldStatementList(walletType);
  });
}
```

#### **Data Processing in Summary Stats**
```dart
Widget _buildSummaryStats(WalletState walletState, Color color) {
  // Get data from both APIs  
  final summaryData = walletState.sbtHoldSummary?.data ?? [];
  final detailData = walletState.holdStatementListModel?.data ?? [];
  
  // Filter by type
  final filteredSummaryData = summaryData.where((item) =>
    item.type.toString().toLowerCase() == widget.type.toLowerCase()).toList();
  
  // Use sbtholdsummary data if available, fallback to statement data
  final totalAmount = filteredSummaryData.isNotEmpty 
    ? calculateFromSummary() : calculateFromStatements();
}
```

### **API Response Models**

#### **SBT Hold Summary (sbtholdsummary API)**
```dart
class HoldSummaryModel {
  List<Datum>? data;
  dynamic message;
  dynamic status;
  dynamic totalSum;
}

class Datum {
  dynamic amount;
  dynamic commodityName;
  dynamic pfAmount;
  dynamic date;
  dynamic gatepass;
  dynamic warehouseName;
  dynamic type;
  // ... other fields
}
```

#### **Hold Statement List API**
```dart
class HoldStatementListModel {
  List<StatementDatum>? data;
  dynamic status;
  dynamic message;
}

class StatementDatum {
  dynamic type;
  dynamic amount;
}
```

### **Benefits of This Integration**

1. **Rich Data**: SBT hold summary provides detailed commodity info, dates, warehouse details
2. **Fallback Support**: Uses statement list if summary data unavailable
3. **Type Filtering**: Shows only relevant data based on selected type
4. **Better UX**: Comprehensive details in dedicated screen vs simple dialog
5. **API Optimization**: Uses appropriate API for each use case

### **Usage Flow**

1. User opens Wallet Screen
2. Clicks "Hold Summary" button → Opens dialog with basic data (statement list API)
3. Clicks "summary" link in dialog → Opens SBT Summary Screen
4. SBT Summary Screen loads detailed data using `sbtholdsummary` API
5. User sees filtered, comprehensive data for the specific SBT type

## 🎯 **Result**: 
- Wallet dialog: Fast, simple overview
- SBT Summary screen: Detailed, comprehensive data using sbtholdsummary API
- Proper separation of concerns and optimal API usage
