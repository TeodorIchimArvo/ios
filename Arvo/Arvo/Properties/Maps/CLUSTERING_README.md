# Property Map Clustering Feature

## Overview

This document describes the implementation of the clustering feature for property annotations on the MapTiler map. The clustering system automatically groups nearby properties when zoomed out and displays individual property cards when zoomed in, improving map performance and user experience.

## Architecture & SOLID Principles

The clustering implementation follows SOLID principles for maintainability and extensibility:

### 1. Single Responsibility Principle (SRP)
- **ClusterManager**: Handles all clustering logic, including grouping properties and managing cluster/annotation lifecycle
- **ClusterAnnotationView**: Responsible solely for displaying cluster UI
- **PropertyAnnotationView**: Responsible solely for displaying individual property UI
- **MapTilerViewModel**: Coordinates between map, data, and clustering

### 2. Open/Closed Principle (OCP)
- The system is open for extension through protocols but closed for modification
- New clustering algorithms can be added without changing existing code
- Custom annotation views can be created by extending base classes

### 3. Liskov Substitution Principle (LSP)
- Both `ClusterAnnotationView` and `PropertyAnnotationView` extend `MTCustomAnnotationView`
- They can be used interchangeably where annotation views are expected

### 4. Interface Segregation Principle (ISP)
- `PropertyClusterDataSource` protocol provides specific interface for data access
- `ClusterManagerProtocol` defines specific clustering operations
- Clients only depend on methods they actually use

### 5. Dependency Inversion Principle (DIP)
- `ClusterManager` depends on `PropertyClusterDataSource` abstraction, not concrete implementation
- This allows easy testing and different data source implementations

## Key Components

### ClusterManager
**Location**: `Arvo/Arvo/Properties/Maps/ClusterManager.swift`

The main controller for clustering logic:
- Determines when to show clusters vs individual annotations based on zoom level
- Groups nearby properties using distance-based clustering algorithm
- Manages lifecycle of cluster and annotation views
- Handles user interactions (cluster taps, property taps)

**Key Configuration**:
```swift
private let clusterZoomThreshold: Double = 12.0              // Show clusters below this zoom
private let showSingleAsClusterThreshold: Double = 12.0      // Show singles as clusters below this
private let baseClusteringDistance: Double = 0.01            // Base distance at zoom 12 (degrees)
// Note: Actual distance scales 1x-10x based on zoom level (zoom-aware clustering)
```

### ClusterAnnotationView
**Location**: `Arvo/Arvo/Properties/Maps/ClusterAnnotationView.swift`

Custom view for displaying property clusters:
- Circular badge showing number of properties in cluster
- Color-coded by cluster size (larger = more prominent)
- Size scales based on number of properties
- Animated tap feedback
- Zoom level scaling

**Visual Design**:
- 2-5 properties: Blue cluster
- 6-10 properties: Indigo cluster
- 11-20 properties: Purple cluster
- 21+ properties: Pink cluster

### PropertyClusterDataSource Protocol
**Location**: `Arvo/Arvo/Properties/Maps/ClusterManager.swift`

Abstraction for providing property data to the cluster manager:
```swift
protocol PropertyClusterDataSource {
    func getProperties() -> [PropertyCardModel]
}
```

This allows different data sources (API, local cache, mock data) without changing clustering logic.

## How It Works

### Zoom-Based Display Logic

1. **Zoom Level < 12.0** (Cluster Mode - Zoomed Out)
   - ALL properties are shown as cluster badges (circular badges)
   - Multiple properties nearby: Shows cluster badge with count (e.g., "5")
   - Single isolated property: Shows small cluster badge with "1"
   - **Single tap** on multi-property cluster: Zooms in by 2 levels
   - **Double tap** on multi-property cluster: Zooms directly to reveal individual properties (zoom 12.5)
   - **Single/Double tap** on single-property cluster: Opens property details
   - **NO individual property cards** are shown to avoid clutter

2. **Zoom Level >= 12.0** (Individual Mode - Zoomed In)
   - All properties are shown as **individual property card annotations**
   - Each annotation shows property title, price, and full details
   - Tapping an annotation navigates to property details
   - Full interactivity with detailed information

### Clustering Algorithm

The clustering uses a distance-based greedy algorithm:

1. Start with first property as cluster center
2. Find all properties within `clusteringDistance` (0.01 degrees ≈ 1.1 km)
3. Group them into a cluster
4. Remove grouped properties from remaining pool
5. Repeat until all properties are assigned
6. Calculate cluster center as average of all property coordinates

### State Transitions

```
Map Loads
    ↓
Properties Loaded
    ↓
Check Zoom Level
    ↓
  ┌─────────────────┐
  │  Zoom < 12.0?   │
  └────┬──────┬─────┘
       │      │
      Yes    No
       │      │
       ↓      ↓
  Show     Show
 Clusters   All
       ↓      ↓
User Zooms In/Out
       ↓
  Re-evaluate
```

## Usage

### Enable/Disable Clustering

```swift
// In MapTilerViewModel
viewModel.isClusteringEnabled = true  // Enable clustering (default)
viewModel.isClusteringEnabled = false // Show all annotations always
```

### Customize Zoom Threshold

Modify the threshold in `ClusterManager.swift`:

```swift
private let clusterZoomThreshold: Double = 12.0 // Adjust this value
```

### Customize Clustering Distance

Modify the distance in `ClusterManager.swift`:

```swift
private let clusteringDistance: Double = 0.01 // Adjust this value (degrees)
```

### Handle Cluster Tap Events

```swift
clusterManager.onClusterTapped = { cluster in
    print("Cluster tapped with \(cluster.count) properties")
    // Custom behavior here
}
```

### Handle Property Tap Events

```swift
clusterManager.onPropertyTapped = { property in
    print("Property tapped: \(property.title)")
    // Navigate to property details
}
```

## Testing

### Manual Testing Checklist

- [ ] **Zoom Out** (< 12.0): Verify properties group into clusters
- [ ] **Zoom In** (>= 12.0): Verify individual properties are shown
- [ ] **Cluster Tap**: Verify map zooms in to show properties
- [ ] **Property Tap**: Verify navigation to property details
- [ ] **Pinch Zoom**: Verify smooth transition between clusters/properties
- [ ] **GeoJSON Buildings**: Verify building polygons still appear
- [ ] **Property Count**: Verify correct count shown in clusters
- [ ] **Performance**: Verify smooth scrolling/zooming with many properties

### Unit Testing

Test files can be created for:
- `ClusterManager` clustering algorithm
- Distance calculations
- Zoom threshold logic
- Data source protocol implementations

## Performance Considerations

1. **Clustering Complexity**: O(n²) in worst case, but typically O(n) with distance cutoff
2. **Annotation Lifecycle**: Annotations are removed and recreated on zoom threshold crossings
3. **Memory**: Only visible annotations are kept in memory
4. **Smooth Transitions**: Animations smoothen the cluster ↔ individual transitions

## Customization Guide

### Custom Cluster Appearance

Modify `ClusterAnnotationView.swift`:
- Change colors in `getColorForClusterSize()`
- Adjust sizes in `calculateSize()`
- Modify icon in `setupView()`

### Custom Clustering Algorithm

1. Create new class implementing `ClusterManagerProtocol`
2. Implement custom clustering logic in `clusterProperties()`
3. Inject into `MapTilerViewModel`

### Custom Data Source

1. Create class conforming to `PropertyClusterDataSource`
2. Implement `getProperties()` method
3. Pass to `ClusterManager` initializer

## Known Limitations

1. Clustering recalculates on every zoom threshold crossing (could be optimized with caching)
2. Cluster size is based on simple distance (could use viewport-based clustering)
3. Maximum tested with ~100 properties (may need optimization for thousands)

## Future Enhancements

1. **Viewport-Based Clustering**: Cluster based on screen pixels, not degrees
2. **Hierarchical Clustering**: Use quadtree or similar for better performance
3. **Cluster Preview**: Show property thumbnails on cluster tap before zooming
4. **Smart Zoom**: Calculate optimal zoom level based on cluster density
5. **Filter Integration**: Cluster only properties matching current filters
6. **Cluster Animation**: Animate cluster split/merge on zoom changes

## References

- [MapTiler SDK iOS Documentation](https://docs.maptiler.com/mobile-sdk/ios/)
- [MapTiler Clustering Examples](https://docs.maptiler.com/sdk-js/examples/cluster/)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)

---

**Last Updated**: October 5, 2025  
**Version**: 1.0.0

