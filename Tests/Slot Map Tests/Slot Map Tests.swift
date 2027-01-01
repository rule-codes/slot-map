import Buffer_Linear
import Buffer_Sharing
import Buffer_Test_Support
import Index
import Memory
import Slot_Map
import Storage
import Store
import Testing

private typealias Slots<E: ~Copyable> =
    Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>

enum `SlotMap Tests` {}

extension `SlotMap Tests` {
    @Suite
    struct `Slot Map Column Law Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `the shared generational column obeys the seam ledger laws`() throws {
            let violations = try Seam.Ledger.violations(
                makeEmpty: { () throws(Memory.Pool.Error) in Buffer<Slots<Int>>.Shared(try Slots<Int>(slotCapacity: 4)) },
                element: { $0 }
            )
            #expect(violations.isEmpty, "\(violations)")
        }
    }
}

extension `SlotMap Tests` {
    @Suite
    struct `Slot Map Core Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `insert, contains, withElement, remove, stale handles, counts`() throws {
            var m = try SlotMap<Int>(slotCapacity: 4)
            let isEmpty = m.isEmpty
            #expect(isEmpty)
            let h1 = try m.insert(10)
            let h2 = try m.insert(20)
            let n = m.count
            #expect(n == Index<Int>.Count(UInt(2)))
            let free = m.freeCapacity
            #expect(free == Index<Int>.Count(UInt(2)))
            let v = try m.withElement(at: h2) { copy $0 }
            #expect(v == 20)
            try m.modify(at: h1) { $0 += 1 }
            let v1 = try m.withElement(at: h1) { copy $0 }
            #expect(v1 == 11)
            let removed: Int? = m.remove(h1)
            #expect(removed == 11)
            let stale: Int? = m.remove(h1)
            #expect(stale == nil)
            let hasH1 = m.contains(h1)
            let hasH2 = m.contains(h2)
            #expect(!hasH1)
            #expect(hasH2)
        }

        @Test
        func `forEach walks occupied slots; removeAll stales everything`() throws {
            var m = try SlotMap<Int>(slotCapacity: 4)
            let h1 = try m.insert(1)
            try m.insert(2)
            _ = m.remove(h1)
            try m.insert(3)
            var seen: [Int] = []
            m.forEach { seen.append($0) }
            #expect(seen.sorted() == [2, 3])
            m.removeAll()
            let isEmpty = m.isEmpty
            #expect(isEmpty)
            var seen2: [Int] = []
            m.forEach { seen2.append($0) }
            #expect(seen2.isEmpty)
        }

        @Test
        func `pinned clone keeps handles live on both values`() throws {
            var m = try SlotMap<Int>(slotCapacity: 4)
            let h = try m.insert(7)
            var c = m.clone()
            let onBoth = m.contains(h) && c.contains(h)
            #expect(onBoth)
            try c.modify(at: h) { $0 = 70 }
            let mine = try m.withElement(at: h) { copy $0 }
            let theirs = try c.withElement(at: h) { copy $0 }
            #expect(mine == 7)
            #expect(theirs == 70)
        }
    }
}

extension `SlotMap Tests` {
    @Suite
    struct `Slot Map CoW Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `sibling handles survive a copy-on-write detach — live and stale alike`() throws {
            var a = try SlotMap<Int>.Shared(slotCapacity: 4)
            let hStale = try a.insert(1)
            _ = a.remove(hStale)
            let hLive = try a.insert(2)
            let b = a
            try a.insert(3)
            let aCount = a.count
            let bCount = b.count
            #expect(aCount == Index<Int>.Count(UInt(2)))
            #expect(bCount == Index<Int>.Count(UInt(1)))
            let liveOnBoth = a.contains(hLive) && b.contains(hLive)
            #expect(liveOnBoth)
            let staleOnBoth = a.contains(hStale) || b.contains(hStale)
            #expect(!staleOnBoth)
            let aV = try a.withElement(at: hLive) { copy $0 }
            let bV = try b.withElement(at: hLive) { copy $0 }
            #expect(aV == 2)
            #expect(bV == 2)
        }

        @Test
        func `mutation through a handle detaches; the sibling keeps the old element`() throws {
            var a = try SlotMap<Int>.Shared(slotCapacity: 2)
            let h = try a.insert(5)
            let b = a
            try a.modify(at: h) { $0 = 50 }
            let mine = try a.withElement(at: h) { copy $0 }
            let theirs = try b.withElement(at: h) { copy $0 }
            #expect(mine == 50)
            #expect(theirs == 5)
            let removedFromA: Int? = a.remove(h)
            #expect(removedFromA == 50)
            let stillOnB = b.contains(h)
            #expect(stillOnB)
        }

        @Test
        func `generic clone always detaches; removeAll detaches`() throws {
            var a = try SlotMap<Int>.Shared(slotCapacity: 2)
            let h = try a.insert(9)
            var c = a.clone()
            try c.modify(at: h) { $0 = 90 }
            let mine = try a.withElement(at: h) { copy $0 }
            #expect(mine == 9)
            let b = a
            a.removeAll()
            let aEmpty = a.isEmpty
            let bHas = b.contains(h)
            #expect(aEmpty)
            #expect(bHas)
        }

        @Test
        func `a clone owns its column from the start, where a copy still shares it`() {
            typealias Column = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear
            let original = __SlotMap(store: Buffer<Column>.Shared(Column(minimumCapacity: .init(clamping: 2))))
            var copied = original
            var cloned = original.clone()
            let copyIsAlone = copied.store.isUnique
            let cloneIsAlone = cloned.store.isUnique
            #expect(!copyIsAlone)
            #expect(cloneIsAlone)
            #expect(original.count == copied.count)
        }
    }
}

extension `SlotMap Tests` {
    @Suite
    struct `Slot Map Teardown Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `the direct lane tears down live slots via the leaf oracle`() throws {
            let census = Model.Census()
            do {
                var m = try SlotMap<Tracked>(slotCapacity: 4)
                try m.insert(Tracked(id: 1, census: census))
                let h2 = try m.insert(Tracked(id: 2, census: census))
                if let removed: Tracked = m.remove(h2) {
                    let id = removed.id
                    #expect(id == 2)
                } else {
                    Issue.record("expected the removed element")
                }
                #expect(census.died == [1])
            }
            #expect(census.died == [1, 0])
        }

        @Test
        func `the boxed move-only lane tears down via the box drain`() throws {
            let census = Model.Census()
            do {
                var m = try SlotMap<Tracked>.Shared(slotCapacity: 4)
                try m.insert(Tracked(id: 7, census: census))
                try m.insert(Tracked(id: 8, census: census))
                let n = m.count
                #expect(n == Index<Tracked>.Count(UInt(2)))
                #expect(census.died.isEmpty)
            }
            #expect(census.born.count == 2)
            #expect(census.isExact)
        }
    }
}

extension `SlotMap Tests` {
    @Suite
    struct `Slot Map Failure Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `insert on a full map throws full and leaves the map unchanged`() throws {
            var m = try SlotMap<Int>(slotCapacity: 2)
            let h1 = try m.insert(1)
            try m.insert(2)
            do throws(SlotMap<Int>.Error) {
                try m.insert(3)
                Issue.record("insert on a full map returned a handle")
            } catch {
                #expect(error == .full)
            }
            let n = m.count
            #expect(n == Index<Int>.Count(UInt(2)))
            _ = m.remove(h1)
            let h3 = try m.insert(3)
            let v = try m.withElement(at: h3) { copy $0 }
            #expect(v == 3)
        }

        @Test
        func `insert on a full shared map throws full and leaves the map unchanged`() throws {
            var m = try SlotMap<Int>.Shared(slotCapacity: 1)
            try m.insert(1)
            let sibling = m
            do throws(SlotMap<Int>.Shared.Error) {
                try m.insert(2)
                Issue.record("insert on a full shared map returned a handle")
            } catch {
                #expect(error == .full)
            }
            let n = m.count
            let siblingCount = sibling.count
            #expect(n == Index<Int>.Count(UInt(1)))
            #expect(siblingCount == Index<Int>.Count(UInt(1)))
        }

        @Test
        func `insert on a full move-only map throws full and destroys the rejected element`() throws {
            let census = Model.Census()
            do {
                var m = try SlotMap<Tracked>(slotCapacity: 1)
                try m.insert(Tracked(id: 1, census: census))
                do throws(SlotMap<Tracked>.Error) {
                    try m.insert(Tracked(id: 2, census: census))
                    Issue.record("insert on a full map returned a handle")
                } catch {
                    #expect(error == .full)
                }
                #expect(census.died == [1])
            }
            #expect(census.died == [1, 0])
        }

        @Test
        func `a stale handle makes withElement and withMutableElement throw stale`() throws {
            var m = try SlotMap<Int>(slotCapacity: 2)
            let h = try m.insert(1)
            _ = m.remove(h)
            try m.insert(2)
            var called = false
            do throws(SlotMap<Int>.Error) {
                _ = try m.withElement(at: h) { copy $0 }
                Issue.record("withElement accepted a stale handle")
            } catch {
                #expect(error == .stale)
            }
            do throws(SlotMap<Int>.Error) {
                try m.modify(at: h) { _ in called = true }
                Issue.record("withMutableElement accepted a stale handle")
            } catch {
                #expect(error == .stale)
            }
            #expect(!called)
        }

        @Test
        func `a stale handle on a shared map throws stale without detaching`() throws {
            var m = try SlotMap<Int>.Shared(slotCapacity: 2)
            let h = try m.insert(1)
            _ = m.remove(h)
            let live = try m.insert(2)
            let sibling = m
            do throws(SlotMap<Int>.Shared.Error) {
                _ = try m.withElement(at: h) { copy $0 }
                Issue.record("withElement accepted a stale handle")
            } catch {
                #expect(error == .stale)
            }
            do throws(SlotMap<Int>.Shared.Error) {
                try m.modify(at: h) { $0 = 99 }
                Issue.record("withMutableElement accepted a stale handle")
            } catch {
                #expect(error == .stale)
            }
            let mine = try m.withElement(at: live) { copy $0 }
            let theirs = try sibling.withElement(at: live) { copy $0 }
            #expect(mine == 2)
            #expect(theirs == 2)
        }
    }
}

private typealias Tracked = Model.Element.Tracked

extension `SlotMap Tests` {
    @Suite
    struct `Slot Map Sendable Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test(arguments: [0, UInt(Int.max), UInt.max])
        func `a capacity of no slots or past the address space is refused`(capacity: UInt) {
            #expect(throws: Memory.Pool.Error.self) {
                _ = try SlotMap<Int>(slotCapacity: Index<Int>.Count(capacity)).isEmpty
            }
            #expect(throws: Memory.Pool.Error.self) {
                _ = try SlotMap<Int>.Shared(slotCapacity: Index<Int>.Count(capacity)).isEmpty
            }
            #expect(throws: Memory.Pool.Error.self) {
                _ = try SlotMap<Tracked>.Shared(slotCapacity: Index<Tracked>.Count(capacity)).isEmpty
            }
        }

        @Test
        func `sendable composes through both columns`() throws {
            let a = try SlotMap<Int>(slotCapacity: 1)
            requireSendable(a)
            let b = try SlotMap<Int>.Shared(slotCapacity: 1)
            requireSendable(b)
            #expect(Bool(true))
        }
    }
}

private func requireSendable<T: Sendable & ~Copyable>(_ value: borrowing T) {}
