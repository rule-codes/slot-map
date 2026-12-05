public import Buffer
public import Buffer_Sharing
public import Store

extension __SlotMap
where
    S: ~Copyable,
    S: Store.`Protocol` & Buffer.`Protocol`
{

    public typealias Shared = __SlotMap<Buffer<S>.Shared>
}
