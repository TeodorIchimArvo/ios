# Clustering Quick Start Guide

## TL;DR

The clustering feature automatically groups property markers when zoomed out and shows individual properties when zoomed in. **It's enabled by default** and works automatically.

## How It Works

### User Experience
1. **Zoomed Out** (< level 12) → ALL properties shown as cluster badges (even singles show as "1")
2. **Zoomed In** (≥ level 12) → ALL properties shown as detailed property cards
3. **Single Tap Cluster** → Zooms in by 2 levels (gradual zoom)
4. **Double Tap Cluster** → Zooms directly to reveal all properties (fast zoom to level 12.5)
5. **Tap Single-Property Badge** → Opens property details directly
6. **Tap Property Card** → Opens property details

### Key Files Created
```
Maps/
├── ClusterAnnotationView.swift      # Cluster UI (circular badge)
├── ClusterManager.swift             # Clustering logic
├── CLUSTERING_README.md             # Full documentation
└── CLUSTERING_QUICK_START.md        # This file
```

### Files Modified
```
Maps/
├── MapTilerViewModel.swift          # Added clustering support
└── MockMapTilerViewModel.swift      # Updated for testing
```

## Quick Configuration

### Toggle Clustering On/Off
```swift
// In your view model
viewModel.isClusteringEnabled = true  // Default: clusters enabled
viewModel.isClusteringEnabled = false // Show all properties always
```

### Change Zoom Thresholds
Open `ClusterManager.swift` and modify:
```swift
private let clusterZoomThreshold: Double = 12.0        // Show clusters below this
private let hideIndividualThreshold: Double = 10.0     // Hide singles below this
```

### Change Clustering Distance
Open `ClusterManager.swift` and modify:
```swift
private let clusteringDistance: Double = 0.01  // Distance in degrees (~1.1 km)
```

## Testing Checklist

Run the app and verify:
- ✅ Clusters appear when zoomed out
- ✅ Individual properties appear when zoomed in
- ✅ Tapping cluster zooms in
- ✅ Tapping property opens details
- ✅ GeoJSON buildings still work
- ✅ Existing features not broken

## SOLID Principles Applied

| Principle | Implementation |
|-----------|----------------|
| **SRP** | Each class has one responsibility (ClusterManager = clustering, ClusterAnnotationView = UI) |
| **OCP** | Extendable through protocols, no need to modify existing code |
| **LSP** | Both annotation types extend MTCustomAnnotationView |
| **ISP** | Focused protocols (PropertyClusterDataSource, ClusterManagerProtocol) |
| **DIP** | ClusterManager depends on abstractions, not concrete classes |

## Key Classes

### ClusterManager
- **Purpose**: Manages clustering logic
- **When to use**: Already used by MapTilerViewModel
- **Customization**: Subclass and override `clusterProperties()`

### ClusterAnnotationView
- **Purpose**: Displays cluster badge UI
- **Customization**: Modify colors, sizes, icons

### PropertyClusterDataSource
- **Purpose**: Provides property data
- **Implementation**: `DefaultPropertyDataSource` (already wired)

## Common Issues

### Clusters not appearing?
- Check `isClusteringEnabled = true`
- Verify zoom level < 12.0
- Check console for errors

### Properties not showing when zoomed in?
- Verify zoom level >= 12.0
- Check property data is loaded
- Verify `loadProperties()` was called

### Cluster tap not zooming?
- Check `onClusterTapped` callback
- Verify map view is responsive

## API Reference

### ClusterManager Methods
```swift
updateClusters(for: zoomLevel)       // Update display for zoom
removeAllAnnotations()               // Clear all annotations
getClusterThreshold() -> Double      // Get current threshold
updateAnnotationsForZoom(zoomLevel)  // Update scaling only
```

### Callbacks
```swift
clusterManager.onPropertyTapped = { property in ... }
clusterManager.onClusterTapped = { cluster in ... }
```

## Need More Info?

Read the full documentation in `CLUSTERING_README.md`

---

**Quick Start Version**: 1.0.0

