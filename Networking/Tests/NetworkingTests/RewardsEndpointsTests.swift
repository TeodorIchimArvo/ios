//
//  RewardsEndpointsTests.swift
//  NetworkingTests
//
//  Pins URL path / method / auth / query for the rewards GET endpoints so
//  a refactor never silently changes the wire contract the backend expects.
//

import XCTest
@testable import Networking

final class RewardsEndpointsTests: XCTestCase {
    // MARK: - GET /rewards/me

    func test_getMyRewardsEndpoint_buildsExpectedRequest() throws {
        let endpoint = GetMyRewardsEndpoint()
        XCTAssertEqual(endpoint.api, .backendCore)
        XCTAssertEqual(endpoint.method, .get)
        XCTAssertEqual(endpoint.path, "/rewards/me")
        XCTAssertEqual(endpoint.authentication, .user)
        XCTAssertTrue(endpoint.query.isEmpty, "GET /rewards/me takes no query parameters")
        XCTAssertNil(
            try endpoint.body(parameters: endpoint.parameters),
            "GET endpoint must produce no HTTP body"
        )
    }

    // MARK: - GET /rewards/transactions

    func test_getRewardTransactionsEndpoint_defaultInit_emitsDefaultLimitAndPage() throws {
        let endpoint = GetRewardTransactionsEndpoint()
        XCTAssertEqual(endpoint.api, .backendCore)
        XCTAssertEqual(endpoint.method, .get)
        XCTAssertEqual(endpoint.path, "/rewards/transactions")
        XCTAssertEqual(endpoint.authentication, .user)
        XCTAssertEqual(
            endpoint.query,
            [
                URLQueryItem(name: "limit", value: "12"),
                URLQueryItem(name: "page", value: "1")
            ]
        )
        XCTAssertNil(
            try endpoint.body(parameters: endpoint.parameters),
            "GET endpoint must produce no HTTP body"
        )
    }

    func test_getRewardTransactionsEndpoint_customInit_emitsProvidedLimitAndPage() throws {
        let endpoint = GetRewardTransactionsEndpoint(limit: 25, page: 3)
        XCTAssertEqual(
            endpoint.query,
            [
                URLQueryItem(name: "limit", value: "25"),
                URLQueryItem(name: "page", value: "3")
            ]
        )
    }

    // MARK: - GET /rewards/milestones

    func test_getRewardsMilestonesEndpoint_buildsExpectedRequest() throws {
        let endpoint = GetRewardsMilestonesEndpoint()
        XCTAssertEqual(endpoint.api, .backendCore)
        XCTAssertEqual(endpoint.method, .get)
        XCTAssertEqual(endpoint.path, "/rewards/milestones")
        XCTAssertEqual(endpoint.authentication, .user)
        XCTAssertTrue(endpoint.query.isEmpty, "GET /rewards/milestones takes no query parameters")
        XCTAssertNil(
            try endpoint.body(parameters: endpoint.parameters),
            "GET endpoint must produce no HTTP body"
        )
    }
}
