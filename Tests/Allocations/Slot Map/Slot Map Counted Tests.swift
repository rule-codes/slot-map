#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Index
    import Slot_Map
    import Testing

    extension Allocations {
        static let capacity = Index<Swift.Int>.Count(Swift.UInt(8))
        static let element: Swift.Int = 7

        static func unique() throws -> SlotMap<Swift.Int> {
            var map = try SlotMap<Swift.Int>(slotCapacity: Self.capacity)
            _ = try map.insert(3)
            return map
        }

        static func shared() throws -> SlotMap<Swift.Int>.Shared {
            var map = try SlotMap<Swift.Int>.Shared(slotCapacity: Self.capacity)
            _ = try map.insert(3)
            return map
        }

        @Test
        func `__SlotMap.init(slotCapacity:) by hand`() {
            Self.record("__SlotMap.init(slotCapacity: Index<E>.Count) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>", expected: 3) {
                do { Benchmark.consume(try SlotMap<Swift.Int>(slotCapacity: Self.capacity).isEmpty) } catch {}
            }
        }

        @Test
        func `__SlotMap.init(slotCapacity:) shared by hand`() {
            Self.record("__SlotMap.init(slotCapacity: Index<E>.Count) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared", expected: 4) {
                do { Benchmark.consume(try SlotMap<Swift.Int>.Shared(slotCapacity: Self.capacity).isEmpty) } catch {}
            }
        }

        @Test
        func `__SlotMap.count by hand`() throws {
            let map = try Self.unique()
            Self.record("__SlotMap.count", expected: 0) {
                Benchmark.consume(map.count)
            }
        }

        @Test
        func `__SlotMap.isEmpty by hand`() throws {
            let map = try Self.unique()
            Self.record("__SlotMap.isEmpty", expected: 0) {
                Benchmark.consume(map.isEmpty)
            }
        }

        @Test
        func `__SlotMap.capacity by hand`() throws {
            let map = try Self.unique()
            Self.record("__SlotMap.capacity", expected: 0) {
                Benchmark.consume(map.capacity)
            }
        }

        @Test
        func `__SlotMap.freeCapacity by hand`() throws {
            let map = try Self.unique()
            Self.record("__SlotMap.freeCapacity", expected: 0) {
                Benchmark.consume(map.freeCapacity)
            }
        }

        @Test
        func `__SlotMap.insert(_:) by hand`() throws {
            var map = try Self.unique()
            Self.record("__SlotMap.insert(_: E) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>", expected: 0) {
                do {
                    let handle = try map.insert(Self.element)
                    Benchmark.consume(map.remove(handle))
                } catch {}
            }
        }

        @Test
        func `__SlotMap.insert(_:) shared by hand`() throws {
            var map = try Self.shared()
            Self.record("__SlotMap.insert(_: E) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared", expected: 0) {
                do {
                    let handle = try map.insert(Self.element)
                    Benchmark.consume(map.remove(handle))
                } catch {}
            }
        }

        @Test
        func `__SlotMap.remove(_:) by hand`() throws {
            var map = try Self.unique()
            Self.record("__SlotMap.remove(_: Store.Generational.Handle) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>", expected: 0) {
                do {
                    let handle = try map.insert(Self.element)
                    Benchmark.consume(map.remove(handle))
                } catch {}
            }
        }

        @Test
        func `__SlotMap.remove(_:) shared by hand`() throws {
            var map = try Self.shared()
            Self.record("__SlotMap.remove(_: Store.Generational.Handle) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared", expected: 0) {
                do {
                    let handle = try map.insert(Self.element)
                    Benchmark.consume(map.remove(handle))
                } catch {}
            }
        }

        @Test
        func `__SlotMap.removeAll() by hand`() throws {
            var map = try Self.unique()
            Self.record("__SlotMap.removeAll() where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>", expected: 0) {
                do { _ = try map.insert(Self.element) } catch {}
                map.removeAll()
                Benchmark.consume(map.isEmpty)
            }
        }

        @Test
        func `__SlotMap.removeAll() shared by hand`() throws {
            var map = try Self.shared()
            Self.record("__SlotMap.removeAll() where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared", expected: 0) {
                do { _ = try map.insert(Self.element) } catch {}
                map.removeAll()
                Benchmark.consume(map.isEmpty)
            }
        }

        @Test
        func `__SlotMap.contains(_:) by hand`() throws {
            var map = try Self.unique()
            let handle = try map.insert(Self.element)
            Self.record("__SlotMap.contains(_: Store.Generational.Handle) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>", expected: 0) {
                Benchmark.consume(map.contains(handle))
            }
        }

        @Test
        func `__SlotMap.contains(_:) shared by hand`() throws {
            var map = try Self.shared()
            let handle = try map.insert(Self.element)
            Self.record("__SlotMap.contains(_: Store.Generational.Handle) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared", expected: 0) {
                Benchmark.consume(map.contains(handle))
            }
        }

        @Test
        func `__SlotMap.withElement(at:_:) by hand`() throws {
            var map = try Self.unique()
            let handle = try map.insert(Self.element)
            Self.record("__SlotMap.withElement(at: Store.Generational.Handle, _: (borrowing E) -> R) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>", expected: 0) {
                do { Benchmark.consume(try map.withElement(at: handle) { $0 &+ 1 }) } catch {}
            }
        }

        @Test
        func `__SlotMap.withElement(at:_:) shared by hand`() throws {
            var map = try Self.shared()
            let handle = try map.insert(Self.element)
            Self.record(
                "__SlotMap.withElement(at: Store.Generational.Handle, _: (borrowing E) -> R) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared",
                expected: 0
            ) {
                do { Benchmark.consume(try map.withElement(at: handle) { $0 &+ 1 }) } catch {}
            }
        }

        @Test
        func `__SlotMap.modify(at:_:) by hand`() throws {
            var map = try Self.unique()
            let handle = try map.insert(Self.element)
            Self.record("__SlotMap.modify(at: Store.Generational.Handle, _: (inout E) -> R) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>", expected: 0) {
                do { Benchmark.consume(try map.modify(at: handle) { $0 &+= 1 }) } catch {}
            }
        }

        @Test
        func `__SlotMap.modify(at:_:) shared by hand`() throws {
            var map = try Self.shared()
            let handle = try map.insert(Self.element)
            Self.record("__SlotMap.modify(at: Store.Generational.Handle, _: (inout E) -> R) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared", expected: 0) {
                do { Benchmark.consume(try map.modify(at: handle) { $0 &+= 1 }) } catch {}
            }
        }

        @Test
        func `__SlotMap.forEach(_:) by hand`() throws {
            let map = try Self.unique()
            Self.record("__SlotMap.forEach(_: (borrowing E) -> Void) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>", expected: 0) {
                map.forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `__SlotMap.forEach(_:) shared by hand`() throws {
            let map = try Self.shared()
            Self.record("__SlotMap.forEach(_: (borrowing E) -> Void) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared", expected: 0) {
                map.forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `__SlotMap.clone() by hand`() throws {
            let map = try Self.unique()
            Self.record("__SlotMap.clone() where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>", expected: 3) {
                Benchmark.consume(map.clone().count)
            }
        }

        @Test
        func `__SlotMap.clone() shared by hand`() throws {
            let map = try Self.shared()
            Self.record("__SlotMap.clone() where S: Copyable, S: Store.Protocol", expected: 5) {
                Benchmark.consume(map.clone().count)
            }
        }
    }
#endif
