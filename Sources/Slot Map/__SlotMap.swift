public import Buffer_Shared
public import Index
public import Memory
public import Memory_Allocator
public import Memory_Allocator_Pool
public import Storage
public import Store

@_documentation(visibility: public)
@frozen
public struct __SlotMap<S: ~Copyable>: ~Copyable {

    @usableFromInline
    package var store: S

    @inlinable
    public init(store: consuming S) {
        self.store = store
    }
}

extension __SlotMap where S: ~Copyable {

    @inlinable
    public consuming func take() -> S {
        store
    }
}

extension __SlotMap: Copyable where S: Copyable {}

extension __SlotMap: Sendable where S: Sendable & ~Copyable {}

extension __SlotMap where S: ~Copyable {

    @available(*, deprecated, renamed: "Store.Generational.Handle")
    public typealias Handle = Store.Generational.Handle
}

extension __SlotMap where S: ~Copyable {

    @inlinable
    public init<E: ~Copyable>(slotCapacity: Index<E>.Count)
    where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        self.init(store: S.create(slotCapacity: slotCapacity))
    }

    @inlinable
    public init<E>(slotCapacity: Index<E>.Count)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        self.init(
            store: .init(
                Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>.create(
                    slotCapacity: slotCapacity
                )
            )
        )
    }

    @inlinable
    public init<E: ~Copyable>(slotCapacity: Index<E>.Count)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        self.init(
            store: .init(
                Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>.create(
                    slotCapacity: slotCapacity
                )
            )
        )
    }
}

extension __SlotMap where S: ~Copyable {

    @inlinable
    @discardableResult
    public mutating func insert<E: ~Copyable>(_ element: consuming E) throws(Error) -> Store.Generational.Handle
    where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        guard store.count < store.capacity else {
            throw .full
        }
        return store.insert(element)
    }

    @inlinable
    @discardableResult
    public mutating func insert<E: ~Copyable>(_ element: consuming E) throws(Error) -> Store.Generational.Handle
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        guard store.withColumn({ $0.count < $0.capacity }) else {
            throw .full
        }
        return store.withUnique(consuming: element) { column, element in
            column.insert(element)
        }
    }
}

extension __SlotMap where S: ~Copyable {

    @inlinable
    public mutating func remove<E: ~Copyable>(_ handle: Store.Generational.Handle) -> E?
    where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        store.remove(handle)
    }

    @inlinable
    public mutating func remove<E: ~Copyable>(_ handle: Store.Generational.Handle) -> E?
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        store.withUnique { $0.remove(handle) }
    }

    @inlinable
    public mutating func removeAll<E: ~Copyable>()
    where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        store.removeAll()
    }

    @inlinable
    public mutating func removeAll<E: ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        store.withUnique { $0.removeAll() }
    }
}

extension __SlotMap where S: ~Copyable {

    @inlinable
    public func contains<E: ~Copyable>(_ handle: Store.Generational.Handle) -> Bool
    where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        store.contains(handle)
    }

    @inlinable
    public func contains<E: ~Copyable>(_ handle: Store.Generational.Handle) -> Bool
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        store.withColumn { $0.contains(handle) }
    }

    @inlinable
    public func withElement<E: ~Copyable, R>(
        at handle: Store.Generational.Handle,
        _ body: (borrowing E) -> R
    ) throws(Error) -> R where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        guard store.contains(handle) else {
            throw .stale
        }
        return body(store[handle])
    }

    @inlinable
    public func withElement<E: ~Copyable, R>(
        at handle: Store.Generational.Handle,
        _ body: (borrowing E) -> R
    ) throws(Error) -> R
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        guard store.withColumn({ $0.contains(handle) }) else {
            throw .stale
        }
        return store.withColumn { body($0[handle]) }
    }

    @inlinable
    public mutating func modify<E: ~Copyable, R>(
        at handle: Store.Generational.Handle,
        _ body: (inout E) -> R
    ) throws(Error) -> R where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        guard store.contains(handle) else {
            throw .stale
        }
        return body(&store[handle])
    }

    @available(*, deprecated, renamed: "modify(at:_:)")
    @inlinable
    public mutating func withMutableElement<E: ~Copyable, R>(
        at handle: Store.Generational.Handle,
        _ body: (inout E) -> R
    ) throws(Error) -> R where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        try modify(at: handle, body)
    }

    @inlinable
    public mutating func modify<E: ~Copyable, R>(
        at handle: Store.Generational.Handle,
        _ body: (inout E) -> R
    ) throws(Error) -> R
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        guard store.withColumn({ $0.contains(handle) }) else {
            throw .stale
        }
        return store.withUnique { body(&$0[handle]) }
    }

    @available(*, deprecated, renamed: "modify(at:_:)")
    @inlinable
    public mutating func withMutableElement<E: ~Copyable, R>(
        at handle: Store.Generational.Handle,
        _ body: (inout E) -> R
    ) throws(Error) -> R
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        try modify(at: handle, body)
    }
}

extension __SlotMap where S: ~Copyable {

    @inlinable
    public func forEach<E: ~Copyable>(_ body: (borrowing E) -> Void)
    where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        store.forEach(body)
    }

    @inlinable
    public func forEach<E: ~Copyable>(_ body: (borrowing E) -> Void)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        store.withColumn { $0.forEach(body) }
    }
}

extension __SlotMap where S: Copyable, S: Store.`Protocol` {

    @inlinable
    public borrowing func clone() -> Self {
        var result = copy self
        result.store.unshare()
        return result
    }
}

extension __SlotMap where S: ~Copyable {

    @inlinable
    public func clone<E>() -> Self
    where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        Self(store: store.clone())
    }
}
