//
//  PropertiesEndpointsTests.swift
//  NetworkingTests
//
//  Created by Farid Shabonov on 16.05.2026.
//
//  Pins the URL path and query construction for the three backend-core
//  properties endpoints so a refactor never silently changes the wire
//  contract.
//

import XCTest
@testable import Networking

final class PropertiesEndpointsTests: XCTestCase {
    // MARK: - GET /properties (list)

    func test_listPropertiesEndpoint_defaultPaging_buildsExpectedPath() {
        let endpoint = ListPropertiesEndpoint()
        XCTAssertEqual(endpoint.api, .backendCore)
        XCTAssertEqual(endpoint.method, .get)
        XCTAssertEqual(endpoint.path, "/properties")
        XCTAssertEqual(endpoint.authentication, .user)
        let names = endpoint.query.map(\.name)
        XCTAssertEqual(names, ["page", "limit"], "city is omitted when not supplied")
        XCTAssertEqual(endpoint.query.first(where: { $0.name == "page" })?.value, "1")
        XCTAssertEqual(endpoint.query.first(where: { $0.name == "limit" })?.value, "100")
    }

    func test_listPropertiesEndpoint_withCity_appendsCityQuery() {
        let endpoint = ListPropertiesEndpoint(page: 2, limit: 25, city: "Dubai")
        let names = endpoint.query.map(\.name)
        XCTAssertEqual(names, ["page", "limit", "city"])
        XCTAssertEqual(endpoint.query.first(where: { $0.name == "page" })?.value, "2")
        XCTAssertEqual(endpoint.query.first(where: { $0.name == "limit" })?.value, "25")
        XCTAssertEqual(endpoint.query.first(where: { $0.name == "city" })?.value, "Dubai")
    }

    func test_listPropertiesEndpoint_emptyCity_isOmitted() {
        let endpoint = ListPropertiesEndpoint(page: 1, limit: 100, city: "")
        let names = endpoint.query.map(\.name)
        XCTAssertEqual(names, ["page", "limit"], "empty city must be dropped, not encoded as empty value")
    }

    // MARK: - GET /properties/{id} (details)

    func test_getPropertyDetailsEndpoint_pathContainsExactUUID() throws {
        let uuid = try XCTUnwrap(UUID(uuidString: "00000000-0000-0000-0000-000000001002"))
        let endpoint = GetPropertyDetailsEndpoint(propertyId: uuid)
        XCTAssertEqual(endpoint.api, .backendCore)
        XCTAssertEqual(endpoint.method, .get)
        XCTAssertEqual(endpoint.authentication, .user)
        XCTAssertEqual(
            endpoint.path,
            "/properties/00000000-0000-0000-0000-000000001002",
            "path must embed the exact uppercased UUID from the model so each property maps to its own resource"
        )
    }

    func test_getPropertyDetailsEndpoint_differentUUIDs_produceDifferentPaths() throws {
        let idA = try XCTUnwrap(UUID(uuidString: "11111111-1111-1111-1111-111111111111"))
        let idB = try XCTUnwrap(UUID(uuidString: "22222222-2222-2222-2222-222222222222"))
        let a = GetPropertyDetailsEndpoint(propertyId: idA)
        let b = GetPropertyDetailsEndpoint(propertyId: idB)
        XCTAssertNotEqual(
            a.path,
            b.path,
            "each property id must produce a distinct GET path; otherwise the wrong resource is fetched"
        )
        XCTAssertTrue(a.path.hasSuffix(idA.uuidString))
        XCTAssertTrue(b.path.hasSuffix(idB.uuidString))
    }

    // MARK: - POST /properties/{id}/clicks

    func test_recordPropertyClickEndpoint_pathContainsExactUUID() throws {
        let uuid = try XCTUnwrap(UUID(uuidString: "00000000-0000-0000-0000-000000001002"))
        let endpoint = RecordPropertyClickEndpoint(propertyId: uuid)
        XCTAssertEqual(endpoint.api, .backendCore)
        XCTAssertEqual(endpoint.method, .post)
        XCTAssertEqual(endpoint.authentication, .user)
        XCTAssertEqual(
            endpoint.path,
            "/properties/00000000-0000-0000-0000-000000001002/clicks"
        )
    }
}
