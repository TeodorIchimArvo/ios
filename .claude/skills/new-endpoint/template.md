# Endpoint templates

Seven shapes covering everything in `Networking/Sources/Networking/Core/Requests/` today. Pick the closest match, copy, replace placeholders.

Placeholders:
- `<Name>` — endpoint name in PascalCase (no `Endpoint` suffix), e.g. `ListWalletTransactions`
- `<ResponseType>` — the `Decodable` model in `Models/`
- `<BodyType>` — the `Codable` body model in `Models/`
- `<group>` — the `Core/Requests/` subfolder, e.g. `Wallet`

---

## Template 1 — `GET`, no parameters

Reference: `Core/Requests/Terms/GetCurrentTermsEndpoint.swift`

```swift
//
//  <Name>Endpoint.swift
//  Networking
//

import Foundation

/// `GET <path>` — <one-line description>.
public struct <Name>Endpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "<path>"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
```

Façade:
```swift
public func <camelName>() async throws -> <ResponseType> {
    try await client.request(request: <Name>Endpoint(), responseType: <ResponseType>.self)
}
```

---

## Template 2 — `GET`, query params

Reference: `Core/Requests/Wallet/ListWalletTransactionsEndpoint.swift`

```swift
import Foundation

/// `GET <path>?<param1>&<param2>` — <one-line description>.
public struct <Name>Endpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "<path>"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user
    public let query: [URLQueryItem]

    public init(<param1>: Int = 12, <param2>: Int = 1) {
        self.query = [
            URLQueryItem(name: "<param1>", value: String(<param1>)),
            URLQueryItem(name: "<param2>", value: String(<param2>))
        ]
    }
}
```

For optional / mutually-exclusive query params (e.g. one of three IDs), build the array conditionally:

```swift
public init(id: UUID? = nil, verifyId: String? = nil, cardId: String? = nil) {
    var items: [URLQueryItem] = []
    if let id = id { items.append(URLQueryItem(name: "id", value: id.uuidString)) }
    if let verifyId = verifyId { items.append(URLQueryItem(name: "verifyId", value: verifyId)) }
    if let cardId = cardId { items.append(URLQueryItem(name: "cardId", value: cardId)) }
    self.query = items
}
```

Façade:
```swift
public func <camelName>(<param1>: Int = 12, <param2>: Int = 1) async throws -> <ResponseType> {
    try await client.request(
        request: <Name>Endpoint(<param1>: <param1>, <param2>: <param2>),
        responseType: <ResponseType>.self
    )
}
```

---

## Template 3 — `GET`, path parameter

Reference: `Core/Requests/Orders/GetOrderEndpoint.swift`

```swift
import Foundation

/// `GET <path-template>` — <one-line description>.
public struct <Name>Endpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init(<id>: UUID) {
        self.path = "<path-prefix>/\(<id>.uuidString)"
    }
}
```

Façade:
```swift
public func <camelName>(<id>: UUID) async throws -> <ResponseType> {
    try await client.request(request: <Name>Endpoint(<id>: <id>), responseType: <ResponseType>.self)
}
```

---

## Template 4 — `POST`, no body

Reference: `Core/Requests/Terms/AcceptTermsEndpoint.swift`

```swift
import Foundation

/// `POST <path>` — <one-line description>.
public struct <Name>Endpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "<path>"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user

    public init() {}
}
```

Façade for a body-returning POST:
```swift
public func <camelName>() async throws -> <ResponseType> {
    try await client.request(request: <Name>Endpoint(), responseType: <ResponseType>.self)
}
```

Façade for a fire-and-forget POST (server returns 204 or you don't care about the body):
```swift
public func <camelName>() async throws {
    try await client.request(request: <Name>Endpoint())
}
```

---

## Template 5 — `POST`, body

Reference: `Core/Requests/Deposits/CreateDepositEndpoint.swift`

```swift
import Foundation

/// `POST <path>` — <one-line description>.
public struct <Name>Endpoint: RequestType {
    public typealias Parameters = <BodyType>

    public let api: API = .backendCore
    public let path = "<path>"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user
    public let parameters: <BodyType>?

    public init(body: <BodyType>) {
        self.parameters = body
    }
}
```

Façade:
```swift
public func <camelName>(<arg1>: <ArgType1>, <arg2>: <ArgType2>) async throws -> <ResponseType> {
    let body = <BodyType>(<arg1>: <arg1>, <arg2>: <arg2>)
    return try await client.request(request: <Name>Endpoint(body: body), responseType: <ResponseType>.self)
}
```

If `<BodyType>` doesn't yet exist, add it under `Networking/Sources/Networking/Models/<Domain>.swift`:

```swift
public struct <BodyType>: Codable, Hashable {
    public let <field1>: <Type1>
    public let <field2>: <Type2>

    public init(<field1>: <Type1>, <field2>: <Type2>) {
        self.<field1> = <field1>
        self.<field2> = <field2>
    }
}
```

For discriminated-union body fields (`oneOf` in OpenAPI), see `Networking/Sources/Networking/Models/BackendCoreCommon.swift` — `DepositPaymentSource` is the canonical example.

---

## Template 6 — `POST`, body + path parameter

Reference: `Core/Requests/Orders/CreateCheckoutEndpoint.swift`

```swift
import Foundation

/// `POST <path-template>` — <one-line description>.
public struct <Name>Endpoint: RequestType {
    public typealias Parameters = <BodyType>

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user
    public let parameters: <BodyType>?

    public init(<id>: UUID, body: <BodyType>) {
        self.path = "<path-prefix>/\(<id>.uuidString)/<path-suffix>"
        self.parameters = body
    }
}
```

Façade:
```swift
public func <camelName>(<id>: UUID, <arg1>: <ArgType1>) async throws -> <ResponseType> {
    let body = <BodyType>(<arg1>: <arg1>)
    return try await client.request(
        request: <Name>Endpoint(<id>: <id>, body: body),
        responseType: <ResponseType>.self
    )
}
```

---

## Template 7 — `DELETE`, returns 204

Reference: `Core/Requests/SavedCards/DeleteSavedCardEndpoint.swift` (path-param), `Core/Requests/Cart/ClearCartEndpoint.swift` (no path-param).

With path parameter:
```swift
import Foundation

/// `DELETE <path-template>` — <one-line description>. Returns 204.
public struct <Name>Endpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .delete
    public let authentication: AuthStrategy = .user

    public init(<id>: UUID) {
        self.path = "<path-prefix>/\(<id>.uuidString)"
    }
}
```

Without path parameter:
```swift
import Foundation

/// `DELETE <path>` — <one-line description>. Idempotent; returns 204.
public struct <Name>Endpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "<path>"
    public let method: HTTPMethod = .delete
    public let authentication: AuthStrategy = .user

    public init() {}
}
```

Façade (fire-and-forget):
```swift
public func <camelName>(<id>: UUID) async throws {
    try await client.request(request: <Name>Endpoint(<id>: <id>))
}
```

---

## Public endpoints (`.none` auth)

Only one shape today: `Core/Requests/Terms/GetCurrentTermsEndpoint.swift`. Just swap `authentication: AuthStrategy = .user` for `.none` in any of the templates above. The client will skip the `Authorization` header entirely.

## Supabase Edge endpoints (`.supabaseEdge` API)

No examples in `Core/Requests/` today (the migrated batch is all backend-core). When adding one, set `api: API = .supabaseEdge` and the client will:

- Build the URL against `{supabaseURL}/functions/v1`.
- Inject the Supabase `apikey` header in addition to `Authorization`, regardless of whether `authentication` is `.anon` or `.user`.

Use `.anon` for endpoints that run pre-auth (e.g. `sign-up-validate`); use `.user` for everything else.
