# SBT Hold Summary Usage Guide

## 🎯 Overview
Your SBT Hold Summary is now fully integrated into the wallet state management system using Riverpod. Here are all the ways you can use it:

## 📚 Available Providers

### 1. Main Wallet Provider
```dart
final walletState = ref.watch(walletProvider);
```

### 2. Specific Data Providers
```dart
// Direct access to SBT hold summary data
final holdSummary = ref.watch(sbtHoldSummaryProvider);

// Loading state for UI indicators
final isLoading = ref.watch(isSbtHoldSummaryLoadingProvider);
```

## 🚀 Basic Usage Examples

### 1. **Simple Data Display**
```dart
class MyWalletWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdSummary = ref.watch(sbtHoldSummaryProvider);
    final isLoading = ref.watch(isSbtHoldSummaryLoadingProvider);

    if (isLoading) {
      return const CircularProgressIndicator();
    }

    if (holdSummary == null) {
      return const Text('No hold summary available');
    }

    return Text('Hold items: ${holdSummary.data?.length ?? 0}');
  }
}
```

### 2. **Load Data on Button Press**
```dart
ElevatedButton(
  onPressed: () async {
    await ref.read(walletProvider.notifier).loadSbtHoldSummary('1');
  },
  child: const Text('Load Hold Summary'),
),
```

### 3. **Refresh Data (Pull-to-Refresh)**
```dart
RefreshIndicator(
  onRefresh: () async {
    await ref.read(walletProvider.notifier).refreshSbtHoldSummary('1');
  },
  child: ListView(
    children: [
      // Your wallet content here
    ],
  ),
),
```

### 4. **Watch Complete State with Error Handling**
```dart
class WalletHoldWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletState = ref.watch(walletProvider);
    
    return Column(
      children: [
        // Loading indicator
        if (walletState.isLoadingSbtHoldSummary)
          const LinearProgressIndicator(),
        
        // Error display
        if (walletState.sbtHoldSummaryError != null)
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.red.shade100,
            child: Text(
              'Error: ${walletState.sbtHoldSummaryError}',
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
        
        // Data display
        if (walletState.sbtHoldSummary != null)
          ...walletState.sbtHoldSummary!.data!.map((item) => 
            ListTile(
              title: Text('Trade: ${item.uniqueTradeId}'),
              subtitle: Text('${item.commodity}'),
              trailing: Column(
                children: [
                  if (item.sbtHold != null)
                    Text('SBT: ₹${item.sbtHold}'),
                  if (item.walletHold != null)
                    Text('Wallet: ₹${item.walletHold}'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
```

## 🎨 Using the Pre-built Widget

You can use the ready-made `SbtHoldSummaryWidget`:

```dart
import 'package:investifarm/features/wallet/presentation/widgets/sbt_hold_summary_widget.dart';

// In your screen or widget:
SbtHoldSummaryWidget(
  walletType: '1', // or '2' for different wallet types
  showRefreshButton: true, // Optional refresh button
),
```

## 🔄 State Management Operations

### 1. **Load Data**
```dart
await ref.read(walletProvider.notifier).loadSbtHoldSummary(walletType);
```

### 2. **Refresh Data**
```dart
await ref.read(walletProvider.notifier).refreshSbtHoldSummary(walletType);
```

### 3. **Clear Data**
```dart
ref.read(walletProvider.notifier).clearSbtHoldSummary();
```

## 💡 Advanced Usage Patterns

### 1. **Auto-load on Screen Init**
```dart
class WalletScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  @override
  void initState() {
    super.initState();
    // Auto-load data when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(walletProvider.notifier).loadSbtHoldSummary('1');
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(/* ... */);
  }
}
```

### 2. **Listen to Changes with Actions**
```dart
class WalletScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to state changes and show snackbar on error
    ref.listen<WalletState>(walletProvider, (previous, next) {
      if (next.sbtHoldSummaryError != null && 
          previous?.sbtHoldSummaryError != next.sbtHoldSummaryError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading hold summary: ${next.sbtHoldSummaryError}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return Scaffold(/* ... */);
  }
}
```

### 3. **Calculate Totals**
```dart
Consumer(
  builder: (context, ref, child) {
    final holdSummary = ref.watch(sbtHoldSummaryProvider);
    
    if (holdSummary?.data == null) return const SizedBox();
    
    final totalSbt = holdSummary!.data!.fold<double>(0, (sum, item) {
      return sum + (double.tryParse('${item.sbtHold}') ?? 0);
    });
    
    final totalWallet = holdSummary.data!.fold<double>(0, (sum, item) {
      return sum + (double.tryParse('${item.walletHold}') ?? 0);
    });
    
    return Column(
      children: [
        Text('Total SBT Hold: ₹${totalSbt.toStringAsFixed(2)}'),
        Text('Total Wallet Hold: ₹${totalWallet.toStringAsFixed(2)}'),
        Text('Grand Total: ₹${(totalSbt + totalWallet).toStringAsFixed(2)}'),
      ],
    );
  },
),
```

## 🔍 Helper Methods Available

The `WalletState` class provides these helper methods:

```dart
final walletState = ref.watch(walletProvider);

// Check if data is available
bool hasData = walletState.hasSbtHoldSummary;

// Get all hold summary data
List<Datum> allHolds = walletState.getHoldSummaryByType();

// Direct access to summary
SbtHoldSummaryModel? summary = walletState.getSbtHoldSummary;
```

## 🎯 Best Practices

1. **Always handle loading states** for better UX
2. **Show error messages** to users when API calls fail
3. **Use RefreshIndicator** for pull-to-refresh functionality
4. **Cache data intelligently** - don't reload on every screen visit
5. **Use the pre-built widget** for consistent UI across your app

## 🚨 Common Patterns

### Tab-based Usage (like your current wallet screen):
```dart
TabBarView(
  children: [
    SbtHoldSummaryWidget(walletType: '1'), // Trade wallet
    SbtHoldSummaryWidget(walletType: '2'), // Warehouse wallet
  ],
),
```

This integration provides a robust, reactive state management solution for your SBT hold summary feature! 🎉