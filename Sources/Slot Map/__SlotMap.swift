public import Buffer_Sharing
public import Index
public import Memory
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

extension __SlotMap: Copyable where S: Copyable {}

extension __SlotMap: Sendable where S: Sendable & ~Copyable {}

extension __SlotMap where S: ~Copyable {

    @inlinable
    internal static func _slots<E: ~Copyable>(
        slotCapacity: Index<E>.Count
    ) -> Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        do throws(Memory.Pool.Error) {
            return try Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>(slotCapacity: slotCapacity)
        } catch {
            preconditionFailure("the capacity is zero or does not fit in the address space")
        }
    }

    @inlinable
    public init<E: ~Copyable>(slotCapacity: Index<E>.Count)
    where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        self.init(store: Self._slots(slotCapacity: slotCapacity))
    }

    @inlinable
    public init<E>(slotCapacity: Index<E>.Count)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        self.init(
            store: .init(
                Self._slots(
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
                Self._slots(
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
        guard store.read({ $0.count < $0.capacity }) else {
            throw .full
        }
        return store.modify(consuming: element) { column, element in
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
        store.modify { $0.remove(handle) }
    }

    @inlinable
    public mutating func removeAll<E: ~Copyable>()
    where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E> {
        store.removeAll()
    }

    @inlinable
    public mutating func removeAll<E: ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        store.modify { $0.removeAll() }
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
        store.read { $0.contains(handle) }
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
        guard store.read({ $0.contains(handle) }) else {
            throw .stale
        }
        return store.read { body($0[handle]) }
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

    @inlinable
    public mutating func modify<E: ~Copyable, R>(
        at handle: Store.Generational.Handle,
        _ body: (inout E) -> R
    ) throws(Error) -> R
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        guard store.read({ $0.contains(handle) }) else {
            throw .stale
        }
        return store.modify { body(&$0[handle]) }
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
        store.read { $0.forEach(body) }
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
