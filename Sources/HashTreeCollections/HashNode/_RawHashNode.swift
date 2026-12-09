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

#if !COLLECTIONS_SINGLE_MODULE
import InternalCollectionsUtilities
#endif

/// A type-erased node in a hash tree. This doesn't know about the user data
/// stored in the tree, but it has access to subtree counts and it can be used
/// to freely navigate within the tree structure.
///
/// This construct is powerful enough to implement APIs such as `index(after:)`,
/// `distance(from:to:)`, `index(_:offsetBy:)` in non-generic code.
@usableFromInline
@frozen
internal struct _RawHashNode {
  @usableFromInline
  internal var storage: _RawHashStorage

  @usableFromInline
  internal var count: Int

  @inlinable
  internal init(storage: _RawHashStorage, count: Int) {
    self.storage = storage
    self.count = count
  }
}

extension _RawHashNode {
  @inline(__always)
  internal func read<R>(_ body: (UnsafeHandle) -> R) -> R {
    storage.withUnsafeMutablePointers { header, elements in
      body(UnsafeHandle(header, UnsafeRawPointer(elements)))
    }
  }
}

extension _RawHashNode {
  @inlinable @inline(__always)
  internal var unmanaged: _UnmanagedHashNode {
    _UnmanagedHashNode(storage)
  }

  @inlinable @inline(__always)
  internal func isIdentical(to other: _UnmanagedHashNode) -> Bool {
    other.ref.toOpaque() == Unmanaged.passUnretained(storage).toOpaque()
  }
}

extension _RawHashNode {
  @usableFromInline
  internal func validatePath(_ path: _UnsafePath) {
    var l = _HashLevel.top
    var n = self.unmanaged
    while l < path.level {
      let slot = path.ancestors[l]
      precondition(slot < n.childrenEndSlot)
      n = n.unmanagedChild(at: slot)
      l = l.descend()
    }
    precondition(n == path.node)
    if path._isItem {
      precondition(path.nodeSlot < n.itemsEndSlot)
    } else {
      precondition(path.nodeSlot <= n.childrenEndSlot)
    }
  }
}

/// An unsafe, unowned, type-erased reference to a hash tree node; essentially
/// just a lightweight wrapper around `Unmanaged<_RawHashStorage>`.
///
/// Because such a reference may outlive the underlying object, use sites must
/// be extraordinarily careful to never dereference an invalid
/// `_UnmanagedHashNode`. Doing so results in undefined behavior.
@usableFromInline
@frozen
internal struct _UnmanagedHashNode {
  @usableFromInline
  internal var ref: Unmanaged<_RawHashStorage>

  @inlinable @inline(__always)
  internal init(_ storage: _RawHashStorage) {
    self.ref = .passUnretained(storage)
  }
}
