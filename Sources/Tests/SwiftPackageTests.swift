//===----------------------------------------------------------------------===//
// Copyright © 2026 Apple Inc. and the xcode-project-format project authors
//
// Licensed under Apache License v2.0 with Runtime Library Exception
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
//
//===----------------------------------------------------------------------===//

import Foundation
import Testing
import XcodeProjectFormat

struct SwiftPackageTests {
    private let remoteLocation = XCSchema.SwiftPackageLocation.remote(
        XCSchema.RemoteSwiftPackage(
            repositoryURL: "https://github.com/example/Package.git",
            versionConstraint: .upToNextMajorVersion("1.0.0")
        )
    )

    private let localLocation = XCSchema.SwiftPackageLocation.local(
        XCSchema.LocalSwiftPackage(path: "./LocalPackage")
    )

    private func expectPackage(
        _ package: XCSchema.SwiftPackage,
        encodesTo expectedLines: [String],
        json expectedJSON: XCJSON.Value,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws {
        let encodedJSON = try XCJSON.Encoder.json(for: package)
        let encodedText = try XCJSON.Encoder.text(for: package, options: .defaultOptions)
        let decoded: XCSchema.SwiftPackage = try XCJSON.Decoder.decode(data: Data(encodedText.utf8))

        #expect(encodedJSON == expectedJSON, sourceLocation: sourceLocation)
        #expect(encodedText == expectedLines.stringFromLines(), sourceLocation: sourceLocation)
        #expect(decoded == package, sourceLocation: sourceLocation)
        #expect(decoded.traits == package.traits, sourceLocation: sourceLocation)
    }

    @Test
    func defaultInitializerSetsTraitsToNil() {
        let remote = XCSchema.SwiftPackage(location: remoteLocation)
        let local = XCSchema.SwiftPackage(location: localLocation)

        #expect(remote.traits == nil)
        #expect(local.traits == nil)
    }

    @Test
    func remotePackageWithNilTraitsOmitsKey() throws {
        let package = XCSchema.SwiftPackage(location: remoteLocation, traits: nil)

        try expectPackage(
            package,
            encodesTo: [
                "{",
                "  \"kind\": \"remote\",",
                "  \"repository\": \"https://github.com/example/Package.git\",",
                "  \"version\": {",
                "    \"up-to-next-major-version\": \"1.0.0\",",
                "  },",
                "}",
            ],
            json: [
                "kind": "remote",
                "repository": "https://github.com/example/Package.git",
                "version": [
                    "up-to-next-major-version": "1.0.0",
                ],
            ]
        )
    }

    @Test
    func localPackageWithNilTraitsOmitsKey() throws {
        let package = XCSchema.SwiftPackage(location: localLocation, traits: nil)

        try expectPackage(
            package,
            encodesTo: [
                "{",
                "  \"kind\": \"local\",",
                "  \"path\": \"./LocalPackage\",",
                "}",
            ],
            json: [
                "kind": "local",
                "path": "./LocalPackage",
            ]
        )
    }

    @Test
    func remotePackageWithEmptyTraitsEncodesCompactEmptyArray() throws {
        let package = XCSchema.SwiftPackage(location: remoteLocation, traits: [])

        try expectPackage(
            package,
            encodesTo: [
                "{",
                "  \"kind\": \"remote\",",
                "  \"repository\": \"https://github.com/example/Package.git\",",
                "  \"version\": {",
                "    \"up-to-next-major-version\": \"1.0.0\",",
                "  },",
                "  \"traits\": [],",
                "}",
            ],
            json: [
                "kind": "remote",
                "repository": "https://github.com/example/Package.git",
                "version": [
                    "up-to-next-major-version": "1.0.0",
                ],
                "traits": [],
            ]
        )
    }

    @Test
    func localPackageWithEmptyTraitsEncodesCompactEmptyArray() throws {
        let package = XCSchema.SwiftPackage(location: localLocation, traits: [])

        try expectPackage(
            package,
            encodesTo: [
                "{",
                "  \"kind\": \"local\",",
                "  \"path\": \"./LocalPackage\",",
                "  \"traits\": [],",
                "}",
            ],
            json: [
                "kind": "local",
                "path": "./LocalPackage",
                "traits": [],
            ]
        )
    }

    @Test
    func remotePackageWithNonEmptyTraitsEncodesMultilineArray() throws {
        let package = XCSchema.SwiftPackage(location: remoteLocation, traits: ["Firestore"])

        try expectPackage(
            package,
            encodesTo: [
                "{",
                "  \"kind\": \"remote\",",
                "  \"repository\": \"https://github.com/example/Package.git\",",
                "  \"version\": {",
                "    \"up-to-next-major-version\": \"1.0.0\",",
                "  },",
                "  \"traits\": [",
                "    \"Firestore\",",
                "  ],",
                "}",
            ],
            json: [
                "kind": "remote",
                "repository": "https://github.com/example/Package.git",
                "version": [
                    "up-to-next-major-version": "1.0.0",
                ],
                "traits": ["Firestore"],
            ]
        )
    }

    @Test
    func localPackageWithNonEmptyTraitsEncodesMultilineArray() throws {
        let package = XCSchema.SwiftPackage(location: localLocation, traits: ["Firestore"])

        try expectPackage(
            package,
            encodesTo: [
                "{",
                "  \"kind\": \"local\",",
                "  \"path\": \"./LocalPackage\",",
                "  \"traits\": [",
                "    \"Firestore\",",
                "  ],",
                "}",
            ],
            json: [
                "kind": "local",
                "path": "./LocalPackage",
                "traits": ["Firestore"],
            ]
        )
    }

    @Test
    func decodingExplicitNullTraitsProducesNil() throws {
        let remoteText = [
            "{",
            "  \"kind\": \"remote\",",
            "  \"repository\": \"https://github.com/example/Package.git\",",
            "  \"version\": {",
            "    \"up-to-next-major-version\": \"1.0.0\",",
            "  },",
            "  \"traits\": null,",
            "}",
        ].stringFromLines()
        let localText = [
            "{",
            "  \"kind\": \"local\",",
            "  \"path\": \"./LocalPackage\",",
            "  \"traits\": null,",
            "}",
        ].stringFromLines()

        let decodedRemote: XCSchema.SwiftPackage = try XCJSON.Decoder.decode(
            data: Data(remoteText.utf8)
        )
        let decodedLocal: XCSchema.SwiftPackage = try XCJSON.Decoder.decode(
            data: Data(localText.utf8)
        )

        #expect(decodedRemote == XCSchema.SwiftPackage(location: remoteLocation, traits: nil))
        #expect(decodedRemote.traits == nil)
        #expect(decodedLocal == XCSchema.SwiftPackage(location: localLocation, traits: nil))
        #expect(decodedLocal.traits == nil)
    }

    @Test
    func projectRoundTripPreservesEmptyTraits() throws {
        var project = XCSchema.Project.emptyTestValue
        project.packages = [
            XCSchema.SwiftPackage(location: remoteLocation, traits: []),
            XCSchema.SwiftPackage(location: localLocation, traits: nil),
            XCSchema.SwiftPackage(location: localLocation, traits: ["Firestore"]),
        ]

        let encodedData = try project.jsonRepresentation()
        let encodedText = try #require(String(data: encodedData, encoding: .utf8))
        let decoded = try XCSchema.Project(jsonRepresentation: encodedData)

        #expect(decoded == project)
        #expect(decoded.packages[0].traits == [])
        #expect(decoded.packages[1].traits == nil)
        #expect(decoded.packages[2].traits == ["Firestore"])
        #expect(encodedText.contains("      \"traits\": [],\n"))
        #expect(encodedText == [
            "{",
            "  \"build-independent-targets-in-parallel\": false,",
            "  \"default-configuration\": \"\",",
            "  \"localizations\": {",
            "    \"development\": \"en\",",
            "  },",
            "  \"packages\": [",
            "    {",
            "      \"kind\": \"remote\",",
            "      \"repository\": \"https://github.com/example/Package.git\",",
            "      \"version\": {",
            "        \"up-to-next-major-version\": \"1.0.0\",",
            "      },",
            "      \"traits\": [],",
            "    }, {",
            "      \"kind\": \"local\",",
            "      \"path\": \"./LocalPackage\",",
            "    }, {",
            "      \"kind\": \"local\",",
            "      \"path\": \"./LocalPackage\",",
            "      \"traits\": [",
            "        \"Firestore\",",
            "      ],",
            "    },",
            "  ],",
            "  \"files\": [",
            "  ],",
            "  \"products-group\": null,",
            "}",
        ].stringFromLines())
    }
}
