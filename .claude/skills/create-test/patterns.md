# Test Patterns

## Naming

- Test class: `{ClassUnderTest}Tests`
- Test methods: `test_{method}_{scenario}_{expectedResult}`
- Mock classes: `Mock{ProtocolName}`

## AAA Pattern

Every test follows Arrange-Act-Assert with section comments:

```swift
func test_loadData_networkError_setsErrorMessage() async {
    // Arrange
    let mockService = MockPropertiesService()
    mockService.shouldFail = true
    let viewModel = PropertiesViewModel(service: mockService)

    // Act
    await viewModel.loadData()

    // Assert
    XCTAssertNotNil(viewModel.errorMessage)
    XCTAssertFalse(viewModel.isLoading)
}
```

## Mock Template

```swift
final class Mock{ServiceName}: {ServiceProtocol} {
    var {method}CallCount = 0
    var {method}Result: Result<{Success}, Error> = .success({default})
    var shouldFail = false

    func {method}({params}) async throws -> {ReturnType} {
        {method}CallCount += 1
        if shouldFail { throw MockError.intentionalFailure }
        return try {method}Result.get()
    }
}
```

## Async Testing

```swift
// Direct async
func test_asyncMethod_completesSuccessfully() async {
    let result = await sut.fetchData()
    XCTAssertEqual(result.count, 3)
}

// With expectation
func test_asyncMethod_withExpectation() {
    let expectation = expectation(description: "Data loaded")
    Task {
        await sut.fetchData()
        expectation.fulfill()
    }
    waitForExpectations(timeout: 5)
}
```

## Error Testing

```swift
func test_method_invalidInput_throwsValidationError() async {
    do {
        try await sut.process(input: invalidInput)
        XCTFail("Expected error to be thrown")
    } catch let error as ValidationError {
        XCTAssertEqual(error, .invalidInput)
    } catch {
        XCTFail("Unexpected error type: \(error)")
    }
}
```
