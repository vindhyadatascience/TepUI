// SecItemAdd and its three siblings. All items of an app are one secret of the system's vault: they are few and small.

import Foundation
import TepCore

@discardableResult
public func SecItemAdd(_ attributes: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
    Keychain.status {
        let added = try Keychain.add(attributes) // Not in the line below: without a `result` that isn't run.
        result?.pointee = added
    }
}

@discardableResult
@_disfavoredOverload
public func SecItemAdd(_ attributes: CFDictionary, _ result: UnsafeMutablePointer<AnyObject?>) -> OSStatus {
    Keychain.status { result.pointee = try Keychain.add(attributes).map { $0 as AnyObject } }
}

@discardableResult
public func SecItemCopyMatching(_ query: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
    Keychain.status {
        let found = try Keychain.find(query)
        result?.pointee = found
    }
}

@discardableResult
@_disfavoredOverload
public func SecItemCopyMatching(_ query: CFDictionary, _ result: UnsafeMutablePointer<AnyObject?>) -> OSStatus {
    Keychain.status { result.pointee = try Keychain.find(query).map { $0 as AnyObject } }
}

@discardableResult
public func SecItemUpdate(_ query: CFDictionary, _ attributesToUpdate: CFDictionary) -> OSStatus {
    Keychain.status { try Keychain.update(query, with: attributesToUpdate) }
}

@discardableResult
public func SecItemDelete(_ query: CFDictionary) -> OSStatus {
    Keychain.status { try Keychain.delete(query) }
}

struct KeychainError: Error { let status: OSStatus }

enum Keychain {
    typealias Item = [String: Any]

    private static let lock = NSLock()
    /// What makes an item the same as another one.
    private static let keys: [String: [String]] = [
        kSecClassGenericPassword: [kSecAttrService, kSecAttrAccount],
        kSecClassInternetPassword: [
            kSecAttrServer, kSecAttrAccount, kSecAttrProtocol, kSecAttrPort, kSecAttrPath, kSecAttrSecurityDomain, kSecAttrAuthenticationType,
        ],
    ]
    /// These say what to do, and are no part of an item. The access group is the app, and nothing here is shared with others.
    private static let orders: Set<String> = [
        kSecReturnData, kSecReturnAttributes, kSecMatchLimit, kSecUseDataProtectionKeychain, kSecAttrAccessGroup,
    ]

    static func status(_ work: () throws -> Void) -> OSStatus {
        lock.lock()
        defer { lock.unlock() }
        do { try work() } catch { return (error as? KeychainError)?.status ?? errSecNotAvailable }
        return errSecSuccess
    }

    // MARK: The four

    static func add(_ attributes: CFDictionary) throws -> Any? {
        let (query, orders) = try read(attributes)
        guard let data = query[kSecValueData] as? Data, let kind = query[kSecClass] as? String, let keys = keys[kind] else {
            throw KeychainError(status: errSecParam)
        }
        var items = try load()
        guard !items.contains(where: { isSame($0, query, by: keys) }) else { throw KeychainError(status: errSecDuplicateItem) }
        var item = query
        item[kSecValueData] = data
        item[kSecAttrAccessible] = item[kSecAttrAccessible] ?? kSecAttrAccessibleWhenUnlocked
        item[kSecAttrSynchronizable] = item[kSecAttrSynchronizable] ?? false
        item[kSecAttrCreationDate] = Date()
        item[kSecAttrModificationDate] = item[kSecAttrCreationDate]
        try save(items + [item])
        items = [item]
        return answer(items, orders)
    }

    static func find(_ attributes: CFDictionary) throws -> Any? {
        let (query, orders) = try read(attributes)
        let found = try load().filter { matches($0, query) }
        guard !found.isEmpty else { throw KeychainError(status: errSecItemNotFound) }
        return answer(found, orders)
    }

    static func update(_ attributes: CFDictionary, with changes: CFDictionary) throws {
        let (query, _) = try read(attributes)
        let (new, _) = try read(changes, needsClass: false)
        var items = try load()
        let places = items.indices.filter { matches(items[$0], query) }
        guard !places.isEmpty else { throw KeychainError(status: errSecItemNotFound) }
        for place in places {
            items[place].merge(new) { $1 }
            items[place][kSecAttrModificationDate] = Date()
            let keys = keys[items[place][kSecClass] as? String ?? ""] ?? []
            guard !items.indices.contains(where: { $0 != place && isSame(items[$0], items[place], by: keys) }) else {
                throw KeychainError(status: errSecDuplicateItem)
            }
        }
        try save(items)
    }

    static func delete(_ attributes: CFDictionary) throws {
        let (query, _) = try read(attributes)
        let items = try load()
        let kept = items.filter { !matches($0, query) }
        guard kept.count < items.count else { throw KeychainError(status: errSecItemNotFound) }
        try save(kept)
    }

    // MARK: Queries

    private static func read(_ attributes: CFDictionary, needsClass: Bool = true) throws -> (item: Item, orders: Item) {
        var item = Item(), orders = Item()
        for (key, value) in attributes {
            guard let key = key as? String else { throw KeychainError(status: errSecParam) }
            if Self.orders.contains(key) { orders[key] = value; continue }
            switch value {
            case is String, is Data, is Bool, is Int, is Date: item[key] = value
            case let number as NSNumber: item[key] = number.intValue
            default: throw KeychainError(status: errSecParam)
            }
        }
        if needsClass {
            guard let kind = item[kSecClass] as? String else { throw KeychainError(status: errSecParam) }
            guard keys[kind] != nil else { throw KeychainError(status: errSecUnimplemented) }
        }
        return (item, orders)
    }

    /// Apps look for an item with the dictionary that they add it with, so the data in there is no condition.
    private static func matches(_ item: Item, _ query: Item) -> Bool {
        if (query[kSecAttrSynchronizable] as? String) != kSecAttrSynchronizableAny,
           (query[kSecAttrSynchronizable] as? Bool ?? false) != (item[kSecAttrSynchronizable] as? Bool ?? false) { return false }
        return query.allSatisfy { key, value in
            key == kSecValueData || key == kSecAttrSynchronizable || isEqual(item[key], value)
        }
    }

    private static func isSame(_ one: Item, _ other: Item, by keys: [String]) -> Bool {
        isEqual(one[kSecClass], other[kSecClass]) && keys.allSatisfy { isEqual(one[$0], other[$0]) }
            && (one[kSecAttrSynchronizable] as? Bool ?? false) == (other[kSecAttrSynchronizable] as? Bool ?? false)
    }

    private static func isEqual(_ one: Any?, _ other: Any?) -> Bool {
        switch (one, other) {
        case (nil, nil): true
        // No account and an empty one are the same.
        case (nil, let text as String), (let text as String, nil): text.isEmpty
        case (let one as String, let other as String): one == other
        case (let one as Data, let other as Data): one == other
        case (let one as Date, let other as Date): one == other
        case (let one as Int, let other as Int): one == other
        case (let one as Bool, let other as Bool): one == other
        default: false
        }
    }

    private static func answer(_ items: [Item], _ orders: Item) -> Any? {
        let wantsData = orders[kSecReturnData] as? Bool ?? false, wantsRest = orders[kSecReturnAttributes] as? Bool ?? false
        guard wantsData || wantsRest else { return nil }
        let answers = items.map { item -> Any in
            guard wantsRest else { return item[kSecValueData] as? Data ?? Data() }
            return wantsData ? item : item.filter { $0.key != kSecValueData }
        }
        let limit = orders[kSecMatchLimit]
        if limit as? String == kSecMatchLimitAll { return answers }
        if let count = limit as? Int, count > 1 { return Array(answers.prefix(count)) }
        return answers[0]
    }

    // MARK: The vault

    /// Without one the calls fail. A file that anyone can read is no replacement.
    private static func store() throws -> any TepSecretStore {
        if let store = TepPlatformSecrets.store { return store }
        #if os(Linux)
        return SecretServiceStore()
        #elseif os(Windows)
        return DataProtectionStore()
        #else
        throw KeychainError(status: errSecNotAvailable)
        #endif
    }

    private static func load() throws -> [Item] {
        guard let data = try store().read(), !data.isEmpty else { return [] }
        // Never start anew over something unreadable: that would delete it.
        guard let items = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [Item] else {
            throw KeychainError(status: errSecDecode)
        }
        return items
    }

    private static func save(_ items: [Item]) throws {
        try store().write(items.isEmpty ? nil : PropertyListSerialization.data(fromPropertyList: items, format: .binary, options: 0))
    }
}
