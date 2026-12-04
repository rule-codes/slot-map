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
