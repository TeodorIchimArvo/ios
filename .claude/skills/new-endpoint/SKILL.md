---
name: new-endpoint
description: Creates a new endpoint conforming to RequestType under Networking/Sources/Networking/Core/Requests/, plus an optional façade method on EdgeFunctionsService. Covers Supabase Edge and backend-core APIs with .none/.anon/.user auth strategies.
argument-hint: <EndpointName>
disable-model-invocation: true
---

## Prerequisite

- Have the OpenAPI spec source (or Edge Function source) for the endpoint at hand. The Arvo public spec lives at `https://arvo-backend-core-dev.fly.dev/openapi/arvo-public-api.yaml`. Confirm:
  - **path** (exact, including casing and trailing slash)
  - **method** (GET / POST / PUT / PATCH / DELETE)
  - **auth requirement** (the `security:` block — `[]` means public)
  - **request body schema** (if any)
  - **response schema** (including 204 / oneOf cases)
- Run `/prepare <EndpointName>` first if a similar endpoint may already exist.

Create a new endpoint for: $ARGUMENTS

## Architecture context

Endpoints don't reach into networking plumbing — they only describe the request. The client (`Networking/Sources/Networking/Core/DefaultNetworkClient.swift`) is composed of:

- **`RequestBuilder`** — turns the endpoint into a base `URLRequest` (URL, method, body, default + custom headers).
- **`[RequestInterceptor]`** — `SupabaseAuthInterceptor` injects `Authorization` and `apikey` based on `AuthStrategy`. Don't duplicate this in `customHeaders`.
- **`ResponsePerformer`** — `LogoutOnUnauthorizedPerformer` automatically fires `Notification.Name.userShouldLogOut` on any 401, before the error reaches the caller. Endpoint authors never write logout logic.

Cross-cutting concerns (auth, logout, future telemetry / caching) live in the interceptor / performer stack, not in the endpoint or its façade.

## Pre-scaffold research

1. Grep `Networking/Sources/Networking/Core/Requests/` for similar names — don't duplicate.
2. Grep `Networking/Sources/Networking/Models/` for existing body and response types — reuse them rather than redeclaring.
3. Pick the folder under `Core/Requests/` that matches the domain: `Terms`, `Kyc`, `Properties`, `Wallet`, `SavedCards`, `Deposits`, `Cart`, `Orders`. If the endpoint belongs to a new domain, create a new folder.

## Pick a template

Refer to [template.md](template.md). The seven shapes:

| # | Shape | Reference example |
|---|---|---|
| 1 | `GET`, no parameters | `GetCurrentTermsEndpoint` |
| 2 | `GET`, query params | `ListWalletTransactionsEndpoint` |
| 3 | `GET`, path parameter | `GetOrderEndpoint` |
| 4 | `POST`, no body | `AcceptTermsEndpoint` |
| 5 | `POST`, body | `CreateDepositEndpoint` |
| 6 | `POST`, body + path parameter | `CreateCheckoutEndpoint` |
| 7 | `DELETE`, returns 204 | `DeleteSavedCardEndpoint`, `ClearCartEndpoint` |

## File placement

```
Networking/Sources/Networking/Core/Requests/<Group>/<Name>Endpoint.swift
```

- Suffix is always `Endpoint`.
- Filename matches the type name.
- One type per file.

## Required protocol fields

The `RequestType` protocol is defined in `Networking/Sources/Networking/Core/RequestType.swift`. Provide:

- **`api: API`** — `.backendCore` for the Fly.dev backend; `.supabaseEdge` for legacy Supabase Edge Functions.
- **`path: String`** — must start with `/`. Path parameters are interpolated in `init` (e.g. `"/api/v1/orders/\(orderId.uuidString)"`).
- **`method: HTTPMethod`** — `.get`, `.post`, `.put`, `.patch`, `.delete`.
- **`authentication: AuthStrategy`** — `.none` for public endpoints, `.anon` for pre-auth Supabase calls, `.user` for everything authenticated.
- **`parameters: Parameters?`** — only when sending a JSON body. Set `typealias Parameters = <BodyType>` and store the body in `init`.
- **`query: [URLQueryItem]`** — only when the endpoint takes query params. Build in `init`.

The defaults from the `RequestType` extension cover `customHeaders`, `timeout` (30s), `query` (empty), `parameters` (nil), and `body(parameters:)` (JSON-encode with ISO-8601). Override only what differs from those defaults.

## Body and response models

If the JSON body or response schema doesn't already exist in `Models/`:

- Add a `Codable, Hashable` struct mirroring the OpenAPI spec field-for-field.
- Use **camelCase** field names — the new backend-core API is camelCase end-to-end. No `CodingKeys` remap.
- For `oneOf` discriminated unions in requests (e.g. `DepositPaymentSource`), implement custom `init(from:)` / `encode(to:)` that switches on the discriminator field. Reference: `Networking/Sources/Networking/Models/BackendCoreCommon.swift` (`DepositPaymentSource`, `CheckoutPaymentSource`).
- For `oneOf` responses where the variant is determined by which key is present (e.g. `CreateDepositResponse` returning either `pspInstructions` or `wireInstructions`), use the pattern in `Networking/Sources/Networking/Models/Deposits.swift`.
- Reuse common envelopes from `BackendCoreCommon.swift` — `MoneyValue`, `ExchangedMoneyValue`, `PspInstructionsDto`, `WireInstructionsDto`, plus all the lifecycle enums (`BackendOrderState`, `TapDepositState`, etc.).

## Façade on `EdgeFunctionsService`

Add a public method on `EdgeFunctionsService` (in `Networking/Sources/Networking/EdgeFunctionsService.swift`) that constructs the Endpoint and dispatches via `client.request(...)`. This keeps call sites in ViewModels stable.

Example for a body-returning endpoint (see line 388 of `EdgeFunctionsService.swift`):

```swift
public func acceptTerms() async throws -> AcceptTermsResponse {
    try await client.request(request: AcceptTermsEndpoint(), responseType: AcceptTermsResponse.self)
}
```

Example for a void / 204 endpoint:

```swift
public func recordPropertyClick(propertyId: UUID) async throws {
    try await client.request(request: RecordPropertyClickEndpoint(propertyId: propertyId))
}
```

## Pick the right `request` overload

The `NetworkClient` protocol in `Networking/Sources/Networking/Core/NetworkClient.swift` exposes four entry points. Pick the one that matches:

- **`client.request(request:responseType:)`** — when you need a decoded body. Most endpoints use this.
- **`client.request(request:)`** — fire-and-forget. Use for 204 responses you don't need to inspect (clicks, deletes, idempotent cart clears).
- **`client.requestData(request:)`** — when you want raw bytes. Use for binary downloads or when the caller decodes itself.
- **`client.requestRaw(request:)`** — when you need response status / headers. Use for rate-limit `Retry-After`, pagination metadata, or any other header introspection.

## Catching errors at call sites

Façades on `EdgeFunctionsService` throw `NetworkingError` (defined in `Networking/Sources/Networking/Core/NetworkClient.swift`). Callers that need to react to specific HTTP statuses must pattern-match the typed cases — **not** the legacy `EdgeFunctionError.httpError`.

```swift
do {
    let status = try await edgeFunctionsService.getKycStatus()
    // …
} catch NetworkingError.notFound {
    // 404 — e.g. "no applicant yet" for the KYC endpoints.
} catch NetworkingError.unauthorized(let body) {
    // The logout performer already fired Notification.Name.userShouldLogOut.
    // The body carries the BE's structured ErrorResponse if you want to read `code`.
} catch NetworkingError.http(let status, let body, _) {
    // Anything else non-2xx (422, 409, 429 throttling, …).
} catch {
    // Transport / decoding / unknown.
}
```

The 401/403/404 cases all carry `body: Data` so callers can decode the BE's structured `ErrorResponse { code, message, attributes }` (e.g. `KYC.SESSION_CREATION_THROTTLED` with `attributes.throttledUntil`).

## Validation checklist

- [ ] Endpoint struct compiles: `cd Networking && swift build` reports no new errors.
- [ ] Path matches the OpenAPI spec exactly (no trailing slash, correct casing, no missing `/api/v2/` prefix).
- [ ] Auth strategy matches the spec's `security:` block.
- [ ] Body model exists in `Models/` and is referenced by `typealias Parameters = <BodyType>`.
- [ ] Response model exists in `Models/` and is referenced by the façade's `responseType: <Type>.self`.
- [ ] Façade method on `EdgeFunctionsService` preserves any existing public signature.
- [ ] Run `/review-code Networking/Sources/Networking/Core/Requests/<Group>/<Name>Endpoint.swift` on the new file.

## Anti-patterns

- ✗ Adding URL-build / decode logic inline in `EdgeFunctionsService` instead of going through `NetworkClient`.
- ✗ Re-extending `invokeBackendCore` in `EdgeFunctionsService.swift` — that helper is legacy and is kept alive only for un-migrated KYC v1 / user-prefs / countries methods.
- ✗ Using `[String: Any]` dicts as bodies — always type the body with a `Codable` struct.
- ✗ Putting auth headers (`Authorization`, `apikey`) in `customHeaders` — declare via `authentication: AuthStrategy` and let the client inject them.
- ✗ Snake_case `CodingKeys` for backend-core endpoints — the new BE is camelCase end-to-end. Snake-case is only valid on the legacy Supabase Edge Functions (sign-up validate, KYC v1 6-step).
- ✗ Letting an endpoint own a different decoder (custom date strategy, custom key strategy). The client uses ISO-8601 — if the response disagrees, the API is wrong.
- ✗ Setting `customHeaders["Content-Type"]` or `customHeaders["Accept"]` — the client sets these to `application/json` already.
- ✗ Catching `EdgeFunctionError.httpError(...)` from a migrated façade — those throw `NetworkingError.{notFound, unauthorized, forbidden, http}` now. Mixing the two error types silently breaks the catch and falls into the generic `catch` block.
- ✗ Adding `print` statements in the endpoint or façade — `DefaultNetworkClient` already logs the URL, status, request body, and response body (pretty-printed JSON) with `📞` for success and `❌` for failure.
- ✗ Implementing logout / "navigate to login" inside the catch — `LogoutOnUnauthorizedPerformer` already posts `Notification.Name.userShouldLogOut` on every 401. Listen for that notification at the app root, not in per-call sites.

Generate real code — no TODO placeholders.
