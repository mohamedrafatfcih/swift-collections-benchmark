// This file was modified for the SwiftMiner benchmark.
//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2022 - 2024 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
//===----------------------------------------------------------------------===//



extension _HashStack {
  @inlinable
  mutating func push(_ item: Element) {
    assert(_count < capacity)
    self[_count] = item
    _count &+= 1
  }
}

extension _HashStack {
  @inlinable
  mutating func pop() -> Element {
    assert(_count > 0)
    defer { _count &-= 1 }
    return self[_count &- 1]
  }
}

extension _HashStack {
  @inlinable
  mutating func peek() -> Element {
    assert(count > 0)
    return self[_count &- 1]
  }
}

extension _HashStack {
  @inlinable
  @inline(__always)
  internal var count: Int { Int(truncatingIfNeeded: _count) }
}
