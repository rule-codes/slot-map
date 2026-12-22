extension __SlotMap where S: ~Copyable {

    public enum Error: Swift::Error, Equatable {

        case full

        case stale
    }
}
