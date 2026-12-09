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



extension _HashSlot {
  @inlinable @inline(__always)
  internal static var zero: _HashSlot { _HashSlot(0) }
}

extension _HashSlot {
  @inlinable @inline(__always)
  internal var value: Int {
    _HashSlotArithmetic.slotValue(_value)
  }
}

extension _HashSlot: Equatable {
  @inlinable @inline(__always)
  internal static func ==(left: Self, right: Self) -> Bool {
    left._value == right._value
  }
}

extension _HashSlot: Comparable {
  @inlinable @inline(__always)
  internal static func <(left: Self, right: Self) -> Bool {
    left._value < right._value
  }
}

extension _HashSlot: Hashable {
  @inlinable
  internal func hash(into hasher: inout Hasher) {
    hasher.combine(_value)
  }
}

extension _HashSlot: CustomStringConvertible {
  @usableFromInline
  internal var description: String {
    "\(_value)"
  }
}

extension _HashSlot: Strideable {
  @inlinable @inline(__always)
  internal func advanced(by n: Int) -> _HashSlot {
    assert(n >= 0 || value + n >= 0)
    return _HashSlot(_HashSlotArithmetic.slotAdvance(_value, n))
  }

  @inlinable @inline(__always)
  internal func distance(to other: _HashSlot) -> Int {
    if self < other {
      return Int(truncatingIfNeeded: other._value - self._value)
    }
    return -Int(truncatingIfNeeded: self._value - other._value)
  }
}

extension _HashSlot {
  @inlinable @inline(__always)
  internal func next() -> _HashSlot {
    assert(_value < .max)
    return _HashSlot(_HashSlotArithmetic.slotIncrement(_value))
  }

  @inlinable @inline(__always)
  internal func previous() -> _HashSlot {
    assert(_value > 0)
    return _HashSlot(_HashSlotArithmetic.slotDecrement(_value))
  }
}

@usableFromInline
internal enum _HashSlotArithmetic {
  @inlinable
  @inline(__always)
  internal static func slotAdvance(_ value: UInt32, _ delta: Int) -> UInt32 {
    value &+ UInt32(truncatingIfNeeded: delta)
  }

  @inlinable
  @inline(__always)
  internal static func slotIncrement(_ value: UInt32) -> UInt32 {
    value &+ 1
  }

  @inlinable
  @inline(__always)
  internal static func slotDecrement(_ value: UInt32) -> UInt32 {
    value &- 1
  }

  @inlinable
  @inline(__always)
  internal static func slotValue(_ value: UInt32) -> Int {
    Int(truncatingIfNeeded: value)
  }
}
