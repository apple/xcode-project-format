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

struct ProjectStringEncodingTests {
    private func makeProject() throws -> XCSchema.Project {
        try XCSchema.Project(jsonRepresentation: Data(#"{"default-configuration":"Debug","localizations":{"development":"en"},"files":[]}"#.utf8))
    }

    @Test(arguments: ["", "ab", #"a\u0000b"#])
    func roundTripsStringBuildSettings(_ value: String) throws {
        var project = try makeProject()
        project.buildSettings["FOO"] = .string(value)

        let decoded = try XCSchema.Project(jsonRepresentation: project.jsonRepresentation())
        #expect(decoded.buildSettings["FOO"] == .string(value))
    }

    @Test(arguments: [
        (XCSchema.BuildSetting.string("a\u{0}b"), "/build-settings/FOO"),
        (XCSchema.BuildSetting.array(["ab", "a\u{0}b"]), "/build-settings/FOO[1]"),
    ])
    func rejectsNULInBuildSettingValue(_ value: XCSchema.BuildSetting, path: String) throws {
        var project = try makeProject()
        project.buildSettings["FOO"] = value

        do {
            _ = try project.jsonRepresentation()
            Issue.record("Expected serialization to reject NUL")
        } catch {
            #expect(error.localizedDescription == "Cannot encode a string containing NUL at “\(path)”")
        }
    }

    @Test func rejectsNULInBuildSettingName() throws {
        var project = try makeProject()
        let key = "FO\u{0}O"
        project.buildSettings[key] = .string("ab")

        do {
            _ = try project.jsonRepresentation()
            Issue.record("Expected serialization to reject NUL")
        } catch {
            #expect(error.localizedDescription == "Cannot encode a key containing NUL at “/build-settings”: \(key.debugDescription)")
        }
    }
}
