// This file was modified for the SwiftMiner benchmark.
//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Collections open source project
//
// Copyright (c) 2021 - 2024 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
//===----------------------------------------------------------------------===//



extension _HeapNode: Comparable {
  @inlinable @inline(__always)
  internal static func ==(left: Self, right: Self) -> Bool {
    left.offset == right.offset
  }

  @inlinable @inline(__always)
  internal static func <(left: Self, right: Self) -> Bool {
    left.offset < right.offset
  }
}

extension _HeapNode: CustomStringConvertible {
  @usableFromInline
  internal var description: String {
    "(offset: \(offset), level: \(level))"
  }
}

extension _HeapNode {
  @inlinable @inline(__always)
  internal static func level(forOffset offset: Int) -> Int {
    _HeapNode.layoutLevel(offset)
  }

  @inlinable @inline(__always)
  internal static func firstNode(onLevel level: Int) -> _HeapNode {
    assert(level >= 0)
    return _HeapNode(offset: _HeapNode.layoutFirstOffset(level), level: level)
  }

  @inlinable @inline(__always)
  internal static func lastNode(onLevel level: Int) -> _HeapNode {
    assert(level >= 0)
    return _HeapNode(offset: _HeapNode.layoutLastOffset(level), level: level)
  }

  @inlinable @inline(__always)
  internal static func isMinLevel(_ level: Int) -> Bool {
    _HeapNode.layoutIsMinLevel(level)
  }
}

extension _HeapNode {
  /// The root node in the heap.
  @inlinable @inline(__always)
  internal static var root: Self {
    Self.init(offset: 0, level: 0)
  }

  /// The first max node in the heap. (I.e., the left child of the root.)
  @inlinable @inline(__always)
  internal static var leftMax: Self {
    Self.init(offset: 1, level: 1)
  }

  /// The second max node in the heap. (I.e., the right child of the root.)
  @inlinable @inline(__always)
  internal static var rightMax: Self {
    Self.init(offset: 2, level: 1)
  }

  @inlinable @inline(__always)
  internal var isMinLevel: Bool {
    Self.isMinLevel(level)
  }

  @inlinable @inline(__always)
  internal var isRoot: Bool {
    offset == 0
  }
}

extension _HeapNode {
  /// Returns the parent of this index, or `nil` if the index has no parent
  /// (i.e. when this is the root index).
  @inlinable @inline(__always)
  internal func parent() -> Self {
    assert(!isRoot)
    return Self(offset: _HeapIndexArithmetic.Parent.parentOffset(offset), level: level &- 1)
  }

  /// Returns the grandparent of this index, or `nil` if the index has
  /// no grandparent.
  @inlinable @inline(__always)
  internal func grandParent() -> Self? {
    guard offset > 2 else { return nil }
    return Self(offset: _HeapIndexArithmetic.Grandparent.grandparentOffset(offset), level: level &- 2)
  }

  /// Returns the left child of this node.
  @inlinable @inline(__always)
  internal func leftChild() -> Self {
    Self(offset: _HeapIndexArithmetic.LeftChild.leftChildOffset(offset), level: level &+ 1)
  }

  /// Returns the right child of this node.
  @inlinable @inline(__always)
  internal func rightChild() -> Self {
    Self(offset: _HeapIndexArithmetic.RightChild.rightChildOffset(offset), level: level &+ 1)
  }

  @inlinable @inline(__always)
  internal func firstGrandchild() -> Self {
    Self(offset: _HeapIndexArithmetic.FirstGrandchild.firstGrandchildOffset(offset), level: level &+ 2)
  }

  @inlinable @inline(__always)
  internal func lastGrandchild() -> Self {
    Self(offset: _HeapIndexArithmetic.LastGrandchild.lastGrandchildOffset(offset), level: level &+ 2)
  }

  @inlinable
  internal static func allNodes(
    onLevel level: Int,
    limit: Int
  ) -> ClosedRange<Self>? {
    let first = Self.firstNode(onLevel: level)
    guard first.offset < limit else { return nil }
    var last = self.lastNode(onLevel: level)
    if last.offset >= limit {
      last.offset = limit &- 1
    }
    return ClosedRange(uncheckedBounds: (first, last))
  }
}

extension ClosedRange where Bound == _HeapNode {
  @inlinable @inline(__always)
  internal func _forEach(_ body: (_HeapNode) -> Void) {
    assert(
      isEmpty || _HeapNode.level(forOffset: upperBound.offset) == lowerBound.level)
    var node = self.lowerBound
    while node.offset <= self.upperBound.offset {
      body(node)
      node.offset &+= 1
    }
  }
}

@usableFromInline
internal enum _HeapIndexArithmetic {








  @usableFromInline
  internal typealias Parent = _HeapParentOffset

  @usableFromInline
  internal typealias Grandparent = _HeapGrandparentOffset

  @usableFromInline
  internal typealias LeftChild = _HeapLeftChildOffset

  @usableFromInline
  internal typealias RightChild = _HeapRightChildOffset

  @usableFromInline
  internal typealias FirstGrandchild = _HeapFirstGrandchildOffset

  @usableFromInline
  internal typealias LastGrandchild = _HeapLastGrandchildOffset
}

@usableFromInline
internal enum _HeapParentOffset {
  @inlinable
  @inline(__always)
  internal static func parentOffset(_ offset: Int) -> Int {
    (offset &- 1) / 2
  }
}

@usableFromInline
internal enum _HeapGrandparentOffset {
  @inlinable
  @inline(__always)
  internal static func grandparentOffset(_ offset: Int) -> Int {
    (offset &- 3) / 4
  }
}

@usableFromInline
internal enum _HeapLeftChildOffset {
  @inlinable
  @inline(__always)
  internal static func leftChildOffset(_ offset: Int) -> Int {
    offset &* 2 &+ 1
  }
}

@usableFromInline
internal enum _HeapRightChildOffset {
  @inlinable
  @inline(__always)
  internal static func rightChildOffset(_ offset: Int) -> Int {
    offset &* 2 &+ 2
  }
}

@usableFromInline
internal enum _HeapFirstGrandchildOffset {
  @inlinable
  @inline(__always)
  internal static func firstGrandchildOffset(_ offset: Int) -> Int {
    offset &* 4 &+ 3
  }
}

@usableFromInline
internal enum _HeapLastGrandchildOffset {
  @inlinable
  @inline(__always)
  internal static func lastGrandchildOffset(_ offset: Int) -> Int {
    offset &* 4 &+ 6
  }
}
