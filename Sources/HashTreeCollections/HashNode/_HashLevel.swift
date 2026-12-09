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



extension _HashLevel {
  @inlinable @inline(__always)
  internal static var limit: Int {
    _HashLevelArithmetic.levelLimit()
  }

  @inlinable @inline(__always)
  internal static var _step: UInt8 {
    UInt8(truncatingIfNeeded: _Bitmap.bitWidth)
  }

  @inlinable @inline(__always)
  internal static var top: _HashLevel {
    _HashLevel(shift: 0)
  }

  /// The bit position within a hash value that begins the hash slice that is
  /// associated with this level. For collision nodes, this can be larger than
  /// `UInt.bitWidth`.
  @inlinable @inline(__always)
  internal var shift: UInt { UInt(truncatingIfNeeded: _shift) }

  @inlinable @inline(__always)
  internal var isAtRoot: Bool { _shift == 0 }

  @inlinable @inline(__always)
  internal var isAtBottom: Bool { _shift >= UInt.bitWidth }

  @inlinable @inline(__always)
  internal var depth: Int {
    _HashLevelArithmetic.levelDepth(shift)
  }

  @inlinable @inline(__always)
  internal func descend() -> _HashLevel {
    // FIXME: Consider returning nil when we run out of bits
    _HashLevel(_shift: _HashLevelArithmetic.levelIncrement(_shift, Self._step))
  }

  @inlinable @inline(__always)
  internal func ascend() -> _HashLevel {
    assert(!isAtRoot)
    return _HashLevel(_shift: _HashLevelArithmetic.levelDecrement(_shift, Self._step))
  }
}

extension _HashLevel: Equatable {
  @inlinable @inline(__always)
  internal static func ==(left: Self, right: Self) -> Bool {
    left._shift == right._shift
  }
}

extension _HashLevel: Comparable {
  @inlinable @inline(__always)
  internal static func <(left: Self, right: Self) -> Bool {
    left._shift < right._shift
  }
}

@usableFromInline
internal enum _HashLevelArithmetic {
  @inlinable
  @inline(__always)
  internal static func levelIncrement(_ shift: UInt8, _ step: UInt8) -> UInt8 {
    shift &+ step
  }

  @inlinable
  @inline(__always)
  internal static func levelDecrement(_ shift: UInt8, _ step: UInt8) -> UInt8 {
    shift &- step
  }

  @inlinable
  @inline(__always)
  internal static func levelDepth(_ shift: UInt) -> Int {
    (Int(bitPattern: shift) + _Bitmap.bitWidth - 1) / _Bitmap.bitWidth
  }

  @inlinable
  @inline(__always)
  internal static func levelLimit() -> Int {
    (_Hash.bitWidth + _Bitmap.bitWidth - 1) / _Bitmap.bitWidth
  }
}
