# Clustering Architecture Diagram

## System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                         MapTilerView                            │
│                      (SwiftUI Container)                        │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             │ Binds to
                             ↓
┌─────────────────────────────────────────────────────────────────┐
│                      MapTilerViewModel                          │
│  • Properties Management                                        │
│  • Clustering Toggle (isClusteringEnabled)                     │
│  • Zoom Level Tracking                                         │
└───┬──────────────────┬──────────────────┬─────────────────────┘
    │                  │                  │
    │                  │                  │
    ↓                  ↓                  ↓
┌─────────┐    ┌──────────────┐   ┌────────────────┐
│MapTiler │    │ClusterManager│   │DefaultProperty │
│ Manager │    │              │   │  DataSource    │
│         │    │  (Clustering │   │                │
│(GeoJSON)│    │    Logic)    │   │  (Data Feed)   │
└─────────┘    └──────┬───────┘   └────────────────┘
                      │
        ┌─────────────┴─────────────┐
        │                           │
        ↓                           ↓
┌──────────────────┐      ┌──────────────────┐
│ ClusterAnnotation│      │PropertyAnnotation│
│      View        │      │      View        │
│  (Circular       │      │  (Property Card) │
│   Badge)         │      │                  │
└──────────────────┘      └──────────────────┘
```

## Data Flow

### 1. Initial Load

```
User Opens App
      ↓
MapTilerView Initialized
      ↓
MapTilerViewModel.loadProperties()
      ↓
Properties Loaded from API/Mock
      ↓
DefaultPropertyDataSource Created
      ↓
ClusterManager Initialized
      ↓
addMarkersToMap() Called
      ↓
ClusterManager.updateClusters(for: currentZoom)
      ↓
Zoom < 12.0 ? → Show Clusters : Show Individual Properties
```

### 2. Zoom Level Change

```
User Pinches/Zooms Map
      ↓
Map Reports New Zoom Level
      ↓
MapTilerView.setupZoomLevelMonitoring()
      ↓
MapTilerViewModel.updateAnnotationsForZoom(newZoom)
      ↓
┌──────────────────────────────────┐
│  Clustering Enabled?             │
└───────┬──────────────────────────┘
        │
   ┌────┴────┐
   Yes       No
   │         │
   ↓         ↓
Cluster   Legacy
Manager   Behavior
   │         │
   ↓         ↓
Check     Scale
Threshold All
Crossing  Annotations
   │
   ↓
┌──────────────────────┐
│ Crossed Threshold?   │
└───────┬──────────────┘
        │
   ┌────┴────┐
   Yes       No
   │         │
   ↓         ↓
Update    Just
Clusters  Scale
```

### 3. Cluster Tap

```
User Taps Cluster
      ↓
ClusterAnnotationView.handleTap()
      ↓
ClusterManager.handleClusterTap(cluster)
      ↓
Notify onClusterTapped Callback
      ↓
MapView.flyTo(cluster.coordinate, zoom: currentZoom + 2)
      ↓
Zoom Level Change Triggered
      ↓
Zoom crosses threshold (12.0)
      ↓
ClusterManager.updateClusters()
      ↓
Show Individual Properties
```

### 4. Property Tap

```
User Taps Property Annotation
      ↓
PropertyAnnotationView.handleTap()
      ↓
Calls onTap Closure
      ↓
MapTilerViewModel.onAnnotationTapped(property)
      ↓
MapTilerView Updates Navigation Path
      ↓
Navigate to Property Details
```

## Component Responsibilities

### MapTilerViewModel (Coordinator)
```
┌──────────────────────────────────────┐
│ MapTilerViewModel                    │
├──────────────────────────────────────┤
│ + properties: [PropertyCardModel]    │
│ + isClusteringEnabled: Bool          │
│ + currentZoomLevel: Double           │
├──────────────────────────────────────┤
│ + loadProperties()                   │
│ + updateAnnotationsForZoom(zoom)     │
│ + addMarkers()                       │
│ + removeAllMarkers()                 │
└──────────────────────────────────────┘
```

### ClusterManager (Clustering Logic)
```
┌──────────────────────────────────────┐
│ ClusterManager                       │
├──────────────────────────────────────┤
│ - mapView: MTMapView                 │
│ - dataSource: DataSource             │
│ - clusterZoomThreshold: 12.0         │
│ - clusteringDistance: 0.01           │
├──────────────────────────────────────┤
│ + updateClusters(zoom)               │
│ + removeAllAnnotations()             │
│ - clusterProperties()                │
│ - showClusters()                     │
│ - showIndividualAnnotations()        │
└──────────────────────────────────────┘
```

### ClusterAnnotationView (Cluster UI)
```
┌──────────────────────────────────────┐
│ ClusterAnnotationView                │
├──────────────────────────────────────┤
│ - clusterSize: Int                   │
│ - containerView: UIView              │
│ - countLabel: UILabel                │
│ - iconImageView: UIImageView         │
├──────────────────────────────────────┤
│ + updateForZoomLevel(zoom)           │
│ - setupView()                        │
│ - handleTap()                        │
│ - getColorForClusterSize()           │
└──────────────────────────────────────┘
```

### PropertyAnnotationView (Property UI)
```
┌──────────────────────────────────────┐
│ PropertyAnnotationView               │
├──────────────────────────────────────┤
│ - propertyCard: PropertyCardModel    │
│ - containerView: UIView              │
│ - titleLabel: UILabel                │
│ - priceLabel: UILabel                │
├──────────────────────────────────────┤
│ + updateForZoomLevel(zoom)           │
│ + updateHighlighted(bool)            │
│ - setupView()                        │
│ - handleTap()                        │
└──────────────────────────────────────┘
```

## State Machine

```
┌──────────────────┐
│  Initial State   │
│   (No Data)      │
└────────┬─────────┘
         │
         ↓ Load Properties
┌──────────────────┐
│  Properties      │
│   Loaded         │
└────────┬─────────┘
         │
         ↓ Check Zoom
         │
    ┌────┴────┐
    │         │
    ↓         ↓
┌────────┐ ┌────────────┐
│Cluster │ │Individual  │
│  Mode  │ │    Mode    │
│(< 12)  │ │  (≥ 12)    │
└───┬────┘ └─────┬──────┘
    │            │
    │◄───────────┤ Zoom Change
    └────────────►
```

## Protocol Relationships

```
┌───────────────────────────────────────────────────┐
│            PropertyClusterDataSource              │
│                  (Protocol)                       │
│   + getProperties() -> [PropertyCardModel]        │
└───────────────────────────────────────────────────┘
                       △
                       │ implements
                       │
┌──────────────────────────────────────────────────┐
│         DefaultPropertyDataSource                │
│              (Concrete)                          │
│   - properties: [PropertyCardModel]              │
│   + getProperties() -> [PropertyCardModel]       │
└──────────────────────────────────────────────────┘
```

```
┌───────────────────────────────────────────────────┐
│            ClusterManagerProtocol                 │
│                  (Protocol)                       │
│   + updateClusters(for: Double)                   │
│   + removeAllAnnotations()                        │
└───────────────────────────────────────────────────┘
                       △
                       │ implements
                       │
┌──────────────────────────────────────────────────┐
│              ClusterManager                      │
│              (Concrete)                          │
│   + updateClusters(for: Double)                  │
│   + removeAllAnnotations()                       │
│   + getClusterThreshold() -> Double              │
└──────────────────────────────────────────────────┘
```

## Clustering Algorithm Flow

```
┌─────────────────────────────────────────┐
│ Input: [PropertyCardModel]              │
└──────────────────┬──────────────────────┘
                   │
                   ↓
┌─────────────────────────────────────────┐
│ Take first property as cluster center   │
└──────────────────┬──────────────────────┘
                   │
                   ↓
┌─────────────────────────────────────────┐
│ Find all properties within 0.01° radius │
└──────────────────┬──────────────────────┘
                   │
                   ↓
┌─────────────────────────────────────────┐
│ Group them into cluster                 │
└──────────────────┬──────────────────────┘
                   │
                   ↓
┌─────────────────────────────────────────┐
│ Remove grouped properties from pool     │
└──────────────────┬──────────────────────┘
                   │
                   ↓
┌─────────────────────────────────────────┐
│ More properties remaining?              │
└──────────────────┬──────────────────────┘
                   │
              ┌────┴────┐
              Yes       No
              │         │
              └─────►───┘
                   │
                   ↓
┌─────────────────────────────────────────┐
│ Calculate cluster center (avg coords)   │
└──────────────────┬──────────────────────┘
                   │
                   ↓
┌─────────────────────────────────────────┐
│ Create PropertyCluster objects          │
└──────────────────┬──────────────────────┘
                   │
                   ↓
┌─────────────────────────────────────────┐
│ Output: [PropertyCluster]               │
└─────────────────────────────────────────┘
```

## Memory Management

```
MapTilerViewModel (Strong Reference)
        │
        ├─► ClusterManager (Strong)
        │        │
        │        ├─► clusterAnnotations (Strong Array)
        │        │        └─► [ClusterAnnotationView]
        │        │
        │        └─► individualAnnotations (Strong Array)
        │                 └─► [PropertyAnnotationView]
        │
        ├─► mapTilerManager (Strong)
        │
        └─► onAnnotationTapped [weak self] (Weak)
                 │
                 └─► Prevents retain cycles
```

## Thread Safety

```
@MainActor
MapTilerViewModel ──────┐
                        │
@MainActor              │ All UI updates
ClusterManager ─────────┤ on main thread
                        │
@MainActor              │
Annotation Views ───────┘

Background Tasks:
├─ Property Loading (async Task)
├─ GeoJSON Loading (async Task)
└─ Map Animations (async Task)
```

---

**Last Updated**: October 5, 2025  
**Version**: 1.0.0

