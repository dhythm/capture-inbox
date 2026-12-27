import Carbon

final class HotKeyManager {
    private var key: EventHotKeyRef?
    private var handler: EventHandlerRef?
    private var callback: (() -> Void)?
    private let identifier = EventHotKeyID(signature: 0x43494258, id: 1) // CIBX

    func register(_ callback: @escaping () -> Void) -> Bool {
        unregister()
        self.callback = callback
        let target = GetApplicationEventTarget()
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                 eventKind: UInt32(kEventHotKeyPressed))
        let status = InstallEventHandler(target, { _, event, data in
            guard let event, let data else { return OSStatus(eventNotHandledErr) }
            let manager = Unmanaged<HotKeyManager>.fromOpaque(data).takeUnretainedValue()
            var id = EventHotKeyID(signature: 0, id: 0)
            guard GetEventParameter(event, EventParamName(kEventParamDirectObject),
                                    EventParamType(typeEventHotKeyID), nil,
                                    numericCast(MemoryLayout<EventHotKeyID>.size), nil, &id) == noErr,
                  id.signature == manager.identifier.signature,
                  id.id == manager.identifier.id else { return OSStatus(eventNotHandledErr) }
            manager.callback?()
            return noErr
        }, 1, &type, Unmanaged.passUnretained(self).toOpaque(), &handler)
        guard status == noErr,
              RegisterEventHotKey(UInt32(kVK_ANSI_C), UInt32(cmdKey | optionKey),
                                  identifier, target, 0, &key) == noErr else {
            unregister()
            return false
        }
        return true
    }

    func unregister() {
        if let key { UnregisterEventHotKey(key) }
        if let handler { RemoveEventHandler(handler) }
        key = nil
        handler = nil
        callback = nil
    }

    deinit { unregister() }
}
