# SBT Provider Usage Guide

## 🎯 Overview
The SBT (Standardized Commodity Trading) provider manages the commodity data state using Riverpod. It provides comprehensive functionality for loading, filtering, and accessing SBT commodity information.

## 📚 Available Providers

### 1. Main SBT Provider
```dart
final sbtState = ref.watch(sbtProvider);
```

### 2. Convenience Providers
```dart
// Get all commodities list
final commodities = ref.watch(sbtCommoditiesProvider);

// Check loading state
final isLoading = ref.watch(isSbtLoadingProvider);

// Get error message
final error = ref.watch(sbtErrorProvider);

// Check if data is available
final hasData = ref.watch(hasSbtDataProvider);

// Get unique districts
final districts = ref.watch(sbtDistrictsProvider);

// Get unique commodity names
final commodityNames = ref.watch(sbtCommodityNamesProvider);
```

### 3. Filtered Data Providers
```dart
// Get commodities by district
final delhiCommodities = ref.watch(sbtCommoditiesByDistrictProvider('Delhi'));

// Get commodities by name
final wheatCommodities = ref.watch(sbtCommoditiesByNameProvider('Wheat'));

// Get commodities by SBT type
final typeCommodities = ref.watch(sbtCommoditiesBySbtTypeProvider('Type1'));

// Get commodities in price range
final priceRangeMap = {'minPrice': 100.0, 'maxPrice': 500.0};
final commoditiesInRange = ref.watch(sbtCommoditiesInPriceRangeProvider(priceRangeMap));
```

## 🚀 Usage Examples

### Basic Implementation
```dart
class SbtCommoditiesScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(isSbtLoadingProvider);
    final error = ref.watch(sbtErrorProvider);
    final commodities = ref.watch(sbtCommoditiesProvider);
    
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }
    
    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: $error'),
            ElevatedButton(
              onPressed: () => ref.read(sbtProvider.notifier).loadSbtCommodities(),
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      itemCount: commodities.length,
      itemBuilder: (context, index) {
        final commodity = commodities[index];
        return ListTile(
          title: Text(commodity.commodity?.toString() ?? 'Unknown'),
          subtitle: Text(commodity.district?.toString() ?? 'Unknown District'),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Upper: ${commodity.upperCircuit}'),
              Text('Lower: ${commodity.lowerCircuit}'),
            ],
          ),
        );
      },
    );
  }
}
```

### With Pull-to-Refresh
```dart
class RefreshableSbtScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commodities = ref.watch(sbtCommoditiesProvider);
    final isLoading = ref.watch(isSbtLoadingProvider);
    
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(sbtProvider.notifier).refreshSbtCommodities();
      },
      child: ListView.builder(
        physics: AlwaysScrollableScrollPhysics(),
        itemCount: commodities.length,
        itemBuilder: (context, index) {
          // Build your commodity items
        },
      ),
    );
  }
}
```

### Filtering by District
```dart
class DistrictFilteredSbtScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<DistrictFilteredSbtScreen> createState() => _DistrictFilteredSbtScreenState();
}

class _DistrictFilteredSbtScreenState extends ConsumerState<DistrictFilteredSbtScreen> {
  String? selectedDistrict;
  
  @override
  Widget build(BuildContext context) {
    final districts = ref.watch(sbtDistrictsProvider);
    final commodities = selectedDistrict != null
        ? ref.watch(sbtCommoditiesByDistrictProvider(selectedDistrict!))
        : ref.watch(sbtCommoditiesProvider);
    
    return Column(
      children: [
        // District dropdown
        DropdownButton<String>(
          value: selectedDistrict,
          hint: Text('Select District'),
          items: districts.map((district) => DropdownMenuItem(
            value: district,
            child: Text(district),
          )).toList(),
          onChanged: (value) {
            setState(() {
              selectedDistrict = value;
            });
          },
        ),
        
        // Commodities list
        Expanded(
          child: ListView.builder(
            itemCount: commodities.length,
            itemBuilder: (context, index) {
              // Build commodity items
            },
          ),
        ),
      ],
    );
  }
}
```

### Search Functionality
```dart
class SearchableSbtScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<SearchableSbtScreen> createState() => _SearchableSbtScreenState();
}

class _SearchableSbtScreenState extends ConsumerState<SearchableSbtScreen> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  
  @override
  Widget build(BuildContext context) {
    final sbtNotifier = ref.read(sbtProvider.notifier);
    final commodities = sbtNotifier.searchCommodities(searchQuery);
    
    return Column(
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              labelText: 'Search commodities...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
          ),
        ),
        
        // Search results
        Expanded(
          child: ListView.builder(
            itemCount: commodities.length,
            itemBuilder: (context, index) {
              // Build search results
            },
          ),
        ),
      ],
    );
  }
}
```

## 🔧 Available Methods

### SbtNotifier Methods
```dart
final sbtNotifier = ref.read(sbtProvider.notifier);

// Load commodities
await sbtNotifier.loadSbtCommodities();

// Refresh data
await sbtNotifier.refreshSbtCommodities();

// Clear error
sbtNotifier.clearError();

// Reset state
sbtNotifier.resetSbtState();

// Search commodities
final results = sbtNotifier.searchCommodities('wheat');
```

### SbtState Helper Methods
```dart
final sbtState = ref.watch(sbtProvider);

// Check if data is available
bool hasData = sbtState.hasSbtCommodities;

// Get commodities list
List<SbtDatum> allCommodities = sbtState.commoditiesList;

// Get unique districts
List<String> districts = sbtState.uniqueDistricts;

// Get unique commodity names
List<String> commodityNames = sbtState.uniqueCommodities;

// Filter by district
List<SbtDatum> delhiCommodities = sbtState.getCommoditiesByDistrict('Delhi');

// Filter by commodity name
List<SbtDatum> wheatCommodities = sbtState.getCommoditiesByName('Wheat');

// Filter by SBT type
List<SbtDatum> typeCommodities = sbtState.getCommoditiesBySbtType('Type1');

// Filter by price range
List<SbtDatum> priceFiltered = sbtState.getCommoditiesInPriceRange(
  minPrice: 100.0,
  maxPrice: 500.0,
);
```

## 🎯 Best Practices

1. **Always handle loading states** for better UX
2. **Show error messages** to users when API calls fail
3. **Use RefreshIndicator** for pull-to-refresh functionality
4. **Cache data intelligently** - the provider handles this automatically
5. **Use family providers** for filtered data to avoid unnecessary rebuilds
6. **Clear errors appropriately** when user interacts with the UI

## 🔄 Integration with Other Features

### With Authentication
```dart
class AuthAwareSbtScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    
    if (!isAuthenticated) {
      return LoginPrompt();
    }
    
    return SbtCommoditiesScreen();
  }
}
```

### With Wallet Integration
```dart
// You can use SBT data in wallet screens
final sbtState = ref.watch(sbtProvider);
final walletState = ref.watch(walletProvider);

// Combine data from both providers as needed
```

## 📱 Complete Screen Example
```dart
class CompleteSbtScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<CompleteSbtScreen> createState() => _CompleteSbtScreenState();
}

class _CompleteSbtScreenState extends ConsumerState<CompleteSbtScreen> {
  String? selectedDistrict;
  String searchQuery = '';
  
  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(isSbtLoadingProvider);
    final error = ref.watch(sbtErrorProvider);
    final districts = ref.watch(sbtDistrictsProvider);
    
    List<SbtDatum> commodities;
    if (selectedDistrict != null) {
      commodities = ref.watch(sbtCommoditiesByDistrictProvider(selectedDistrict!));
    } else {
      commodities = ref.watch(sbtCommoditiesProvider);
    }
    
    // Apply search filter
    if (searchQuery.isNotEmpty) {
      final sbtNotifier = ref.read(sbtProvider.notifier);
      commodities = sbtNotifier.searchCommodities(searchQuery)
          .where((c) => selectedDistrict == null || c.district == selectedDistrict)
          .toList();
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text('SBT Commodities'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => ref.read(sbtProvider.notifier).refreshSbtCommodities(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter controls
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Search commodities...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                ),
                SizedBox(height: 16),
                DropdownButton<String>(
                  value: selectedDistrict,
                  hint: Text('Filter by District'),
                  isExpanded: true,
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text('All Districts'),
                    ),
                    ...districts.map((district) => DropdownMenuItem(
                      value: district,
                      child: Text(district),
                    )),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedDistrict = value;
                    });
                  },
                ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(sbtProvider.notifier).refreshSbtCommodities(),
              child: _buildContent(isLoading, error, commodities),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildContent(bool isLoading, String? error, List<SbtDatum> commodities) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }
    
    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text('Error loading data'),
            Text(error, style: TextStyle(color: Colors.grey)),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.read(sbtProvider.notifier).clearError();
                ref.read(sbtProvider.notifier).loadSbtCommodities();
              },
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }
    
    if (commodities.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No commodities found'),
            Text('Try adjusting your search or filters'),
          ],
        ),
      );
    }
    
    return ListView.builder(
      physics: AlwaysScrollableScrollPhysics(),
      itemCount: commodities.length,
      itemBuilder: (context, index) {
        final commodity = commodities[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            title: Text(commodity.commodity?.toString() ?? 'Unknown Commodity'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('District: ${commodity.district ?? 'Unknown'}'),
                Text('Type: ${commodity.sbtType ?? 'N/A'}'),
                if (commodity.date != null) Text('Date: ${commodity.date}'),
              ],
            ),
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Upper: ₹${commodity.upperCircuit ?? 0}'),
                Text('Lower: ₹${commodity.lowerCircuit ?? 0}'),
                Text('Qty: ${commodity.quantityLimit ?? 0}'),
              ],
            ),
            onTap: () {
              // Navigate to commodity details or perform action
            },
          ),
        );
      },
    );
  }
}
```

This comprehensive provider gives you all the tools needed to work with SBT commodity data in your Flutter app!