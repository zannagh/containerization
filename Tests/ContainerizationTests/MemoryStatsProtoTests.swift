//===----------------------------------------------------------------------===//
// Copyright © 2026 Apple Inc. and the Containerization project authors.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//   https://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//===----------------------------------------------------------------------===//

import Foundation
import SwiftProtobuf
import Testing

@testable import Containerization

struct MemoryStatsProtoTests {
    @Test func newFieldsRoundTrip() throws {
        var stats = Com_Apple_Containerization_Sandbox_V3_MemoryStats()
        stats.usageBytes = 1
        stats.pgstealKhugepaged = 16
        stats.shmem = 17
        stats.fileMapped = 18
        stats.activeFile = 19
        stats.fileDirty = 20
        stats.fileWriteback = 21
        stats.sock = 22
        let bytes: [UInt8] = try stats.serializedBytes()
        let decoded = try Com_Apple_Containerization_Sandbox_V3_MemoryStats(serializedBytes: bytes)
        #expect(decoded == stats)
        #expect(decoded.shmem == 17)
        #expect(decoded.fileMapped == 18)
        #expect(decoded.activeFile == 19)
        #expect(decoded.fileDirty == 20)
        #expect(decoded.fileWriteback == 21)
        #expect(decoded.sock == 22)
    }

    @Test func oldSenderLeavesNewFieldsZero() throws {
        // An agent that predates fields 17-22 only sends 1-16.
        var old = Com_Apple_Containerization_Sandbox_V3_MemoryStats()
        old.usageBytes = 4096
        old.anon = 2048
        let bytes: [UInt8] = try old.serializedBytes()
        let decoded = try Com_Apple_Containerization_Sandbox_V3_MemoryStats(serializedBytes: bytes)
        #expect(decoded.shmem == 0)
        #expect(decoded.fileMapped == 0)
        #expect(decoded.anon == 2048)
    }

    @Test func jsonNamesMatchProto() throws {
        var stats = Com_Apple_Containerization_Sandbox_V3_MemoryStats()
        stats.fileMapped = 5
        stats.shmem = 6
        let json = try stats.jsonString()
        #expect(json.contains("fileMapped"))
        #expect(json.contains("shmem"))
        let back = try Com_Apple_Containerization_Sandbox_V3_MemoryStats(jsonString: #"{"file_mapped":"5","shmem":"6"}"#)
        #expect(back.fileMapped == 5)
        #expect(back.shmem == 6)
    }

    @Test func writeFileFlagsInit() {
        var flags = WriteFileFlags()
        flags.append = true
        #expect(flags.append)
        #expect(!flags.create)
    }
}
