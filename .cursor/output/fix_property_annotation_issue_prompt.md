# **Prompt: Fix Property Details Loading from Map Annotations**

## **Context**
Property details load correctly when opened from the property list, but fail with "property not found" error when opened from map annotations. Both paths use the same `PropertyCardModel` and navigate to the same `PropertyDetailView`, yet only the annotation path fails. This suggests an issue with how the property ID is preserved or passed through the annotation tap flow.

## **Instructions**

### **Step 1: Add Comprehensive Logging Throughout Annotation Tap Flow**
**Action:** Add detailed logging at every step of the annotation tap flow to trace the property ID from tap to API request.

**Objective:** Identify exactly where the property ID might be getting corrupted or lost in the annotation path.

**Rationale:** The list path works, so the issue is specific to the annotation flow. Logging will reveal if the ID format changes or if there's a capture/closure issue.

**Example:**
```swift
// In PropertyAnnotationView.handleTap()
print("🏠 PropertyAnnotationView.handleTap: Annotation tapped")
print("   Property ID: \(propertyCard.id)")
print("   Property ID (UUID string): \(propertyCard.id.uuidString)")

// In ClusterManager.createIndividualAnnotation closure
print("🏠 PropertyAnnotationView onTap closure called")
print("   Property ID in closure: \(property.id)")
print("   Captured ID string matches: \(property.id.uuidString == propertyIdString)")
```

### **Step 2: Verify PropertyCardModel ID Preservation in Closures**
**Action:** Ensure the property ID is correctly captured and preserved when passed through closure chains in the annotation flow.

**Objective:** Confirm that the `PropertyCardModel` instance maintains its ID correctly through all closure captures.

**Rationale:** Swift structs are value types, so closures capture copies. If the ID conversion happens incorrectly during capture, it could cause issues.

**Example:**
```swift
// Capture ID explicitly to verify preservation
let propertyIdString = property.id.uuidString
let propertyId = property.id

return PropertyAnnotationView(propertyCard: property) { [weak self] in
    // Verify ID matches captured value
    guard property.id.uuidString == propertyIdString else {
        print("❌ ID mismatch in closure!")
        return
    }
    self?.onPropertyTapped?(property)
}
```

### **Step 3: Add ID Validation at Critical Points**
**Action:** Add UUID validation checks before passing the property through each step of the annotation tap flow.

**Objective:** Fail fast if the ID becomes invalid at any point, preventing silent corruption.

**Rationale:** If the ID is corrupted, we want to catch it immediately rather than letting it propagate to the API call where it causes a confusing error.

**Example:**
```swift
// In PropertyAnnotationView.handleTap()
guard UUID(uuidString: propertyCard.id.uuidString) != nil else {
    print("❌ PropertyAnnotationView: Invalid UUID! ID: \(propertyCard.id.uuidString)")
    return
}

// In ClusterManager.onPropertyTapped
guard UUID(uuidString: property.id.uuidString) != nil else {
    print("❌ ClusterManager: Invalid UUID! ID: \(property.id.uuidString)")
    return
}
```

### **Step 4: Verify PropertyDetailView Receives Correct ID**
**Action:** Add logging in `PropertyDetailView.init` to verify the property ID received matches what was sent.

**Objective:** Confirm that SwiftUI's NavigationStack correctly passes the PropertyCardModel without ID corruption.

**Rationale:** NavigationStack uses Hashable for navigation paths. If PropertyCardModel's Hashable implementation has issues, it could cause problems.

**Example:**
```swift
init(propertyCard: PropertyCardModel, ...) {
    print("🏗️ PropertyDetailView.init: Creating view")
    print("   Property ID: \(propertyCard.id)")
    print("   Property ID (UUID string): \(propertyCard.id.uuidString)")
    
    guard UUID(uuidString: propertyCard.id.uuidString) != nil else {
        fatalError("Invalid property ID format in PropertyDetailView init")
    }
    // ... rest of init
}
```

### **Step 5: Compare Property ID Format Between List and Annotation Paths**
**Action:** Add logging to compare the exact property ID format (UUID object, UUID string, character-by-character) when loading from list vs annotation.

**Objective:** Identify any format differences that might cause the backend to reject the annotation path's ID.

**Rationale:** Even if both paths use the same PropertyCardModel, there might be subtle differences in how the ID is accessed or formatted.

**Example:**
```swift
// In PropertyDetailViewModel.loadProperty(from:)
print("📞 PropertyDetailViewModel.loadProperty(from:): Loading property")
print("   Property ID (UUID): \(cardModel.id)")
print("   Property ID (string): \(propertyIdString)")
print("   ID length: \(propertyIdString.count) characters")
print("   ID contains hyphens: \(propertyIdString.contains("-"))")
print("   ID format valid: \(UUID(uuidString: propertyIdString) != nil)")
```

### **Step 6: Ensure Consistent Property Loading Logic**
**Action:** Verify that both list and annotation paths use identical logic for loading property details, particularly the `loadProperty(from:)` method.

**Objective:** Eliminate any code path differences that could cause inconsistent behavior.

**Rationale:** If both paths use the same method with the same PropertyCardModel, they should behave identically. Any differences suggest a bug in the shared code.

**Example:**
```swift
// Both paths should call:
viewModel.loadProperty(from: propertyCard)

// Not:
viewModel.loadProperty(by: propertyCard.id)  // This might have different behavior
```

### **Step 7: Check for PropertyCardModel Hashable/Codable Issues**
**Action:** Verify that PropertyCardModel correctly implements Hashable and that NavigationStack can properly serialize/deserialize it.

**Objective:** Ensure NavigationStack doesn't corrupt the PropertyCardModel when storing it in the navigation path.

**Rationale:** NavigationStack uses Hashable for navigation paths. If PropertyCardModel's Hashable implementation is incorrect, it could cause issues when the path is stored and retrieved.

**Example:**
```swift
// Verify PropertyCardModel.hash(into:) uses id correctly
// Verify PropertiesNavigation.hash(into:) correctly hashes PropertyCardModel
// Check if NavigationStack requires Codable conformance
```

### **Step 8: Test and Verify Fix**
**Action:** Run the app and test both paths, comparing the console logs to identify any differences in ID format or flow.

**Objective:** Confirm that both paths now work identically and that the annotation path no longer fails.

**Rationale:** The comprehensive logging will reveal the exact issue, and the fixes should resolve it.

**Example:**
- Test tapping property from list → verify logs show correct ID format
- Test tapping property from annotation → compare logs with list path
- Verify both paths show identical ID formats and API requests
- Confirm both paths successfully load property details

## **Final Notes**
- The issue is likely related to how PropertyCardModel is captured in closures or how NavigationStack handles it
- Focus on ensuring the property ID remains unchanged from annotation tap through to API request
- The logging will help identify the exact point where the ID becomes invalid
- Both paths should use identical code - any differences are bugs to fix
- Consider that Swift struct value semantics mean closures capture copies, so verify the copy maintains the correct ID

