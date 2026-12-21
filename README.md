# slot-map

Use this package when you store elements, including move-only ones, in a fixed number of slots and refer to them by a handle that must stop working once its element is removed, even after another element reuses the slot.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/slot-map", branch: "main")`
- `.product(name: "Slot Map", package: "slot-map")`

## Products

- `Slot Map` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Slot_Map

- `SlotMap` (typealias)
- `__SlotMap` (struct)
- `__SlotMap.Error` (enum)
- `__SlotMap.Shared` (typealias)
