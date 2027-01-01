import Foundation

/// What says for itself whether it makes a view another one: a property wrapper whose value is kept
/// on the view's node, for example.
protocol _ComparedInput {
    @MainActor func isSameInput(as other: Self) -> Bool
}

/// Finds out whether two values of a type are the same as far as can be told without running
/// anything of the app but `==`. A `false` only costs time, so it is the answer to all doubts.
///
/// How a type is compared is found out once for each type, from its fields.
@MainActor
enum SameInputs {
    static func areSame<T>(_ first: T, _ second: T) -> Bool {
        withUnsafePointer(to: first) { first in
            withUnsafePointer(to: second) { second in
                comparison(of: T.self).areSame(UnsafeRawPointer(first), UnsafeRawPointer(second))
            }
        }
    }

    /// The same for values whose type isn't known.
    static func areSame(anything first: Any, _ second: Any) -> Bool {
        // By the type of what is in it: an `Any` made of a protocol's value in generic code holds that.
        let dynamicType: Any.Type = type(of: first)
        guard dynamicType == type(of: second) else { return false }
        func open<T>(_ type: T.Type) -> Bool {
            guard let first = first as? T, let second = second as? T else { return false }
            return areSame(first, second)
        }
        return _openExistential(dynamicType, do: open)
    }

    /// Whether two arrays, or ranges, are one and the same, with nothing in them that could have changed since: an
    /// object can. An app's own `==` isn't asked, as it may look at an id only.
    static func areIdentical<T>(_ first: T, _ second: T) -> Bool {
        guard _isPOD(T.self) || T.self is any _ArrayInput.Type, isPlainValue(T.self) else { return false }
        return withUnsafeBytes(of: first) { first in withUnsafeBytes(of: second) { first.elementsEqual($0) } }
    }

    /// The part that differs between two arrays of plain values, from the first to the last that isn't the very same.
    static func changedPart<T>(from old: [T], to new: [T]) -> (old: Range<Int>, new: Range<Int>)? {
        guard isPlainValue(T.self) else { return nil }
        return old.withUnsafeBufferPointer { old in
            new.withUnsafeBufferPointer { new in
                func same(_ first: Int, _ second: Int) -> Bool {
                    memcmp(old.baseAddress! + first, new.baseAddress! + second, MemoryLayout<T>.size) == 0
                }
                let shorter = min(old.count, new.count)
                var start = 0, end = 0
                while start < shorter, same(start, start) { start += 1 }
                while end < shorter - start, same(old.count - 1 - end, new.count - 1 - end) { end += 1 }
                return (start..<(old.count - end), start..<(new.count - end))
            }
        }
    }

    private static var plainValues: [ObjectIdentifier: Bool] = [:]

    /// Whether values of a type hold no object, as far as is known.
    static func isPlainValue(_ type: Any.Type) -> Bool {
        if let known = plainValues[ObjectIdentifier(type)] { return known }
        plainValues[ObjectIdentifier(type)] = false // for a type that holds itself
        let isPlain = findPlainValue(type)
        plainValues[ObjectIdentifier(type)] = isPlain
        return isPlain
    }

    private static func findPlainValue(_ type: Any.Type) -> Bool {
        func open<T>(_ type: T.Type) -> Bool { _isPOD(type) }
        if type == String.self || type == URL.self || type == Data.self || _openExistential(type, do: open) { return true }
        if let elements = (type as? any _HoldsElements.Type)?.elementTypes { return elements.allSatisfy(isPlainValue) }
        guard unsafeBitCast(type, to: UnsafePointer<Int>.self).pointee == Kind.struct, fieldCount(type) > 0 else { return false }
        return (0..<fieldCount(type)).allSatisfy { index in
            var field = FieldMetadata()
            let fieldType = fieldType(type, index: index, metadata: &field)
            field.free?(field.name)
            return field.isStrong && isPlainValue(fieldType)
        }
    }

    indirect enum Comparison {
        case never
        case nothing
        /// So many bytes.
        case bytes(Int)
        case closure(returnsNothing: Bool)
        case values((UnsafeRawPointer, UnsafeRawPointer) -> Bool)
        case fields([(offset: Int, comparison: Comparison)])

        @MainActor
        func areSame(_ first: UnsafeRawPointer, _ second: UnsafeRawPointer) -> Bool {
            switch self {
            case .never:
                return false
            case .nothing:
                return true
            case .bytes(let count):
                return memcmp(first, second, count) == 0
            case .closure(let returnsNothing):
                let word = MemoryLayout<UInt>.size
                guard memcmp(first, second, 2 * word) == 0 else { return false }
                guard !returnsNothing, let captured = first.load(fromByteOffset: word, as: UnsafeRawPointer?.self) else { return true }
                // What it captures is in a box, which only this closure has, as the first of the two still holds it.
                // An optimized one that captures only an object has that instead, so a new one looks the same though
                // what it returns has changed. The first word of a box leads to the number of its kind.
                let kind = captured.load(as: UInt.self)
                return kind & 1 == 0 && UnsafeRawPointer(bitPattern: kind)?.load(as: Int.self) == Kind.box
            case .values(let areSame):
                return areSame(first, second)
            case .fields(let fields):
                for field in fields where !field.comparison.areSame(first + field.offset, second + field.offset) {
                    return false
                }
                return true
            }
        }

        var isNever: Bool {
            if case .never = self { return true }
            return false
        }
    }

    private static var comparisons: [ObjectIdentifier: Comparison] = [:]

    static func comparison(of type: Any.Type) -> Comparison {
        if let known = comparisons[ObjectIdentifier(type)] { return known }
        let found = findComparison(of: type)
        comparisons[ObjectIdentifier(type)] = found
        return found
    }

    /// What generic types, or types that aren't generic, don't conform to.
    struct Missing: Hashable {
        let type: UnsafeRawPointer
        let conformance: ObjectIdentifier
    }

    private(set) static var missingConformances: Set<Missing> = []

    /// `type` as a `Conformance`, for example an `any Equatable.Type`, if it is one.
    ///
    /// To find out that a type does not conform, the runtime goes through every conformance in the
    /// program, and it does so again for each type made from the same generic one. The views of a large
    /// app are made of hundreds of those, so a no counts for all of them.
    /// Where only some are Equatable, they can be compared by their fields too.
    private static func conforming<Conformance>(_ type: Any.Type, _ conformance: Conformance.Type) -> Conformance? {
        guard let generic = genericType(of: type) else {
            let kind = unsafeBitCast(type, to: UnsafePointer<Int>.self).pointee
            // These conform to nothing that is asked for here, but a class can.
            return kind == Kind.function || kind == Kind.tuple || kind == Kind.existential ? nil : type as? Conformance
        }
        // `Optional` conditionally conforms to `Equatable` depending on `Wrapped`; never cache a negative
        // conformance on the shared generic descriptor across different `Wrapped` types.
        if unsafeBitCast(type, to: UnsafePointer<Int>.self).pointee == Kind.optional {
            return type as? Conformance
        }
        let missing = Missing(type: generic, conformance: ObjectIdentifier(conformance))
        if missingConformances.contains(missing) { return nil }
        if let found = type as? Conformance { return found }
        missingConformances.insert(missing)
        return nil
    }

    private static var builtinCache: [ObjectIdentifier: Bool] = [:]
    private static var animatableCache: [ObjectIdentifier: Bool] = [:]

    static func isBuiltin(_ type: Any.Type) -> Bool {
        let key = ObjectIdentifier(type)
        if let cached = builtinCache[key] { return cached }
        let result = conforming(type, (any _BuiltinView.Type).self) != nil
        builtinCache[key] = result
        return result
    }

    /// Of an app's own generic views only some can be, so a no counts for all types made from the same one only with
    /// the views of TepUI, which are most of what is on a screen.
    static func isAnimatable(_ type: Any.Type) -> Bool {
        let key = ObjectIdentifier(type)
        if let cached = animatableCache[key] { return cached }
        let result = isBuiltin(type) ? conforming(type, (any Animatable.Type).self) != nil : type is any Animatable.Type
        animatableCache[key] = result
        return result
    }

    /// The runtime's description of a struct or enum, which all types made from a generic one share.
    static func genericType(of type: Any.Type) -> UnsafeRawPointer? {
        let metadata = unsafeBitCast(type, to: UnsafeRawPointer.self)
        let kind = metadata.load(as: Int.self)
        guard kind == Kind.struct || kind == Kind.enum || kind == Kind.optional else { return nil }
        return metadata.load(fromByteOffset: MemoryLayout<UInt>.size, as: UnsafeRawPointer.self)
    }

    /// The runtime's numbers for the kinds of types.
    private enum Kind {
        static let `struct` = 0x200, `enum` = 0x201, optional = 0x202
        static let opaque = 0x300, tuple = 0x301, function = 0x302, existential = 0x303
        static let box = 0x400
    }

    private static func findComparison(of type: Any.Type) -> Comparison {
        // An array of what has a == is quicker to compare with that.
        if let own = conforming(type, (any _ComparedInput.Type).self), !(type is any _ArrayInput.Type && type is any Equatable.Type) { return comparison(ofOwn: own) }
        // One of TepUI's own that doesn't say. An app's own wrapper is compared by its fields, as SwiftUI does: what update()
        // or its value read elsewhere makes no view another one.
        if type is any StatePropertyInstallable.Type || type is any EnvironmentPropertyInstallable.Type { return .never }
        if type is AnyObject.Type { return .bytes(MemoryLayout<UInt>.size) }

        let metadata = unsafeBitCast(type, to: UnsafeRawPointer.self)
        let kind = metadata.load(as: Int.self)
        if kind == Kind.function {
            let word = MemoryLayout<UInt>.size
            // The convention: Swift's own closures are 0.
            guard metadata.load(fromByteOffset: word, as: UInt.self) >> 16 & 0xff == 0 else { return .never }
            return .closure(returnsNothing: metadata.load(fromByteOffset: 2 * word, as: Any.Type.self) == Void.self)
        }
        if let equatable = conforming(type, (any Equatable.Type).self) { return comparison(ofEquatable: equatable) }
        func open<T>(_ type: T.Type) -> (size: Int, isPlain: Bool) { (MemoryLayout<T>.size, _isPOD(type)) }
        let (size, isPlain) = _openExistential(type, do: open)
        switch kind {
        case Kind.struct:
            var fields: [(offset: Int, comparison: Comparison)] = []
            for index in 0..<fieldCount(type) {
                var field = FieldMetadata()
                let fieldType = fieldType(type, index: index, metadata: &field)
                field.free?(field.name)
                // The bytes of a weak reference are not those of a reference.
                guard field.isStrong else { return .never }
                let comparison = comparison(of: fieldType)
                if case .nothing = comparison { continue }
                if comparison.isNever { return .never }
                fields.append((fieldOffset(type, index: index), comparison))
            }
            if fields.isEmpty, fieldCount(type) == 0 { return size == 0 ? .nothing : isPlain ? .bytes(size) : .never }
            return fields.isEmpty ? .nothing : .fields(fields)
        case Kind.optional:
            // Never raw-memcmp POD Optionals: `.none` leaves payload bytes uninitialized on the stack.
            return (type as? any _OptionalInput.Type)?.comparison ?? .never
        case Kind.tuple:
            // The number of elements, their names, and the type and offset of each.
            let word = MemoryLayout<UInt>.size
            let elements = (0..<metadata.load(fromByteOffset: word, as: Int.self)).map { index in
                let element = metadata + (3 + 2 * index) * word
                // Off Apple's systems the offset has only 32 bits, and anything can be in the others.
                return (offset: Int(element.load(fromByteOffset: word, as: UInt32.self)), comparison: comparison(of: element.load(as: Any.Type.self)))
            }
            return elements.contains { $0.comparison.isNever } ? .never : .fields(elements)
        case Kind.existential:
            // The same as for a class. An ArraySlice has such a reference to its elements, and what all empty ones have in
            // common lacks a part of its type on Windows, so the app would end when it is made an `Any`.
            if type == AnyObject.self { return .bytes(MemoryLayout<UInt>.size) }
            func openProtocol<T>(_ type: T.Type) -> Comparison { comparison(ofExistential: type) }
            return _openExistential(type, do: openProtocol)
        case Kind.opaque:
            // A reference, for example to the elements of an array.
            return isPlain || size == MemoryLayout<UInt>.size ? .bytes(size) : .never
        case Kind.enum where !isPlain:
            func openEnum<T>(_ type: T.Type) -> Comparison { comparison(ofEnum: type) }
            return _openExistential(type, do: openEnum)
        default:
            return isPlain ? .bytes(size) : .never
        }
    }

    /// Enums without a `==` that hold values: by the case and what is in it.
    private static func comparison<T>(ofEnum type: T.Type) -> Comparison {
        .values { first, second in
            let first = first.assumingMemoryBound(to: T.self).pointee, second = second.assumingMemoryBound(to: T.self).pointee
            guard let name = enumCaseName(first), let other = enumCaseName(second), strcmp(name, other) == 0 else { return false }
            guard let value = Mirror(reflecting: first).children.first?.value else { return true }
            return Mirror(reflecting: second).children.first.map { areSame(anything: value, $0.value) } ?? false
        }
    }

    /// Values of any type that conforms to a protocol: by what they are.
    private static func comparison<T>(ofExistential type: T.Type) -> Comparison {
        .values { first, second in
            areSame(anything: first.assumingMemoryBound(to: T.self).pointee, second.assumingMemoryBound(to: T.self).pointee)
        }
    }

    private static func comparison<T: _ComparedInput>(ofOwn type: T.Type) -> Comparison {
        .values { first, second in
            first.assumingMemoryBound(to: T.self).pointee.isSameInput(as: second.assumingMemoryBound(to: T.self).pointee)
        }
    }

    private static func comparison<T: Equatable>(ofEquatable type: T.Type) -> Comparison {
        .values { first, second in
            memcmp(first, second, MemoryLayout<T>.size) == 0
                || first.assumingMemoryBound(to: T.self).pointee == second.assumingMemoryBound(to: T.self).pointee
        }
    }
}

@MainActor
private protocol _OptionalInput {
    static var comparison: SameInputs.Comparison { get }
}

extension Optional: _OptionalInput {
    fileprivate static var comparison: SameInputs.Comparison {
        if Wrapped.self is AnyObject.Type { return .bytes(MemoryLayout<Self>.size) }
        // Also where nothing in it can be compared: there is often nothing in it.
        return .values { first, second in
            switch (first.assumingMemoryBound(to: Self.self).pointee, second.assumingMemoryBound(to: Self.self).pointee) {
            case (nil, nil): true
            case (let first?, let second?): SameInputs.areSame(first, second)
            default: false
            }
        }
    }
}

private protocol _ArrayInput {}

private protocol _HoldsElements { static var elementTypes: [Any.Type] { get } }
extension Array: _HoldsElements { static var elementTypes: [Any.Type] { [Element.self] } }
extension Set: _HoldsElements { static var elementTypes: [Any.Type] { [Element.self] } }
extension Optional: _HoldsElements { static var elementTypes: [Any.Type] { [Wrapped.self] } }
extension Dictionary: _HoldsElements { static var elementTypes: [Any.Type] { [Key.self, Value.self] } }

extension Array: _ArrayInput, _ComparedInput {
    func isSameInput(as other: Self) -> Bool {
        count == other.count && zip(self, other).allSatisfy { SameInputs.areSame($0, $1) }
    }
}

extension Dictionary: _ComparedInput {
    func isSameInput(as other: Self) -> Bool {
        count == other.count && allSatisfy { key, value in
            guard let otherValue = other[key] else { return false }
            return SameInputs.areSame(value, otherValue)
        }
    }
}

// MARK: - Cached dynamic-property field layout

/// Caches the dynamic-property fields (`@State`, `@Environment`, `DynamicProperty`, etc.)
/// of each concrete view/modifier type by `ObjectIdentifier`, avoiding `Swift.Mirror` allocation
/// and per-field dynamic casts on repeated evaluations.
@MainActor
enum DynamicPropertyLayout {
    typealias FieldInstaller = @MainActor (
        UnsafeRawPointer,
        ViewNode,
        inout Int,
        EnvironmentValues,
        inout [any EnvironmentPropertyInstallable]
    ) -> Void

    enum Plan {
        case none
        case fields([(offset: Int, install: FieldInstaller)])
        case mirror
    }

    private enum Kind {
        static let `struct` = 0x200
        static let optional = 0x202
        static let existential = 0x303
    }

    private static var plans: [ObjectIdentifier: Plan] = [:]

    static func plan(of type: Any.Type) -> Plan {
        let key = ObjectIdentifier(type)
        if let known = plans[key] { return known }
        let computed = computePlan(of: type)
        plans[key] = computed
        return computed
    }

    static func install<V>(
        of value: V,
        into node: ViewNode,
        slot stateSlot: inout Int,
        environment: EnvironmentValues,
        found: inout [any EnvironmentPropertyInstallable]
    ) {
        switch plan(of: V.self) {
        case .none:
            return
        case .fields(let fields):
            withUnsafePointer(to: value) { pointer in
                let raw = UnsafeRawPointer(pointer)
                for field in fields {
                    field.install(raw + field.offset, node, &stateSlot, environment, &found)
                }
            }
        case .mirror:
            install(in: Mirror(reflecting: value), into: node, slot: &stateSlot, environment: environment, found: &found)
        }
    }

    static func install(
        in mirror: Mirror,
        into node: ViewNode,
        slot stateSlot: inout Int,
        environment: EnvironmentValues,
        found: inout [any EnvironmentPropertyInstallable]
    ) {
        for child in mirror.children {
            installDynamicValue(child.value, into: node, slot: &stateSlot, environment: environment, found: &found)
        }
    }

    private static func computePlan(of type: Any.Type) -> Plan {
        if type is any CustomReflectable.Type { return .mirror }
        let kind = unsafeBitCast(type, to: UnsafePointer<Int>.self).pointee
        guard kind == Kind.struct else { return .mirror }

        let count = fieldCount(type)
        guard count > 0 else { return .none }

        var fields: [(offset: Int, install: FieldInstaller)] = []
        for index in 0..<count {
            var metadata = FieldMetadata()
            let fType = fieldType(type, index: index, metadata: &metadata)
            metadata.free?(metadata.name)

            guard let installer = fieldInstaller(for: fType) else { continue }
            // Weak/unowned references do not use strong-reference layout; fall back to Mirror if one
            // could hold a dynamic property.
            guard metadata.isStrong else { return .mirror }
            fields.append((offset: fieldOffset(type, index: index), install: installer))
        }
        return fields.isEmpty ? .none : .fields(fields)
    }

    fileprivate static func fieldInstaller(for type: Any.Type) -> FieldInstaller? {
        if let both = type as? any (EnvironmentPropertyInstallable & StatePropertyInstallable).Type {
            return makeEnvAndState(both)
        }
        if let envOnly = type as? any EnvironmentPropertyInstallable.Type {
            return makeEnvOnly(envOnly)
        }
        if let stateOnly = type as? any StatePropertyInstallable.Type {
            return makeStateOnly(stateOnly)
        }
        if let custom = type as? any DynamicProperty.Type {
            return makeCustomDynamic(custom)
        }

        let kind = unsafeBitCast(type, to: UnsafePointer<Int>.self).pointee
        if kind == Kind.optional {
            return (type as? any _OptionalDynamicProperty.Type)?.optionalFieldInstaller
        }
        if kind == Kind.existential {
            func open<T>(_ existentialType: T.Type) -> FieldInstaller {
                makeExistential(existentialType)
            }
            return _openExistential(type, do: open)
        }
        return nil
    }

    private static func makeEnvAndState<F: EnvironmentPropertyInstallable & StatePropertyInstallable>(_: F.Type) -> FieldInstaller {
        { ptr, node, stateSlot, environment, found in
            let value = ptr.assumingMemoryBound(to: F.self).pointee
            value.installEnvironment(environment)
            found.append(value)
            value.installState(into: node, slot: stateSlot)
            stateSlot += 1
        }
    }

    private static func makeEnvOnly<F: EnvironmentPropertyInstallable>(_: F.Type) -> FieldInstaller {
        { ptr, _, _, environment, found in
            let value = ptr.assumingMemoryBound(to: F.self).pointee
            value.installEnvironment(environment)
            found.append(value)
        }
    }

    private static func makeStateOnly<F: StatePropertyInstallable>(_: F.Type) -> FieldInstaller {
        { ptr, node, stateSlot, _, _ in
            let value = ptr.assumingMemoryBound(to: F.self).pointee
            value.installState(into: node, slot: stateSlot)
            stateSlot += 1
        }
    }

    private static func makeCustomDynamic<F: DynamicProperty>(_: F.Type) -> FieldInstaller {
        { ptr, node, stateSlot, environment, found in
            var property = ptr.assumingMemoryBound(to: F.self).pointee
            install(of: property, into: node, slot: &stateSlot, environment: environment, found: &found)
            property.update()
        }
    }

    private static func makeExistential<F>(_: F.Type) -> FieldInstaller {
        { ptr, node, stateSlot, environment, found in
            let value = ptr.assumingMemoryBound(to: F.self).pointee
            installDynamicValue(value, into: node, slot: &stateSlot, environment: environment, found: &found)
        }
    }

    private static func installDynamicValue(
        _ value: Any,
        into node: ViewNode,
        slot stateSlot: inout Int,
        environment: EnvironmentValues,
        found: inout [any EnvironmentPropertyInstallable]
    ) {
        // Install environment first so wrappers like @EnvironmentObject and @AppStorage
        // can resolve their environment-injected dependencies before subscribing state.
        let environmentProperty = value as? any EnvironmentPropertyInstallable
        if let environmentProperty {
            environmentProperty.installEnvironment(environment)
            found.append(environmentProperty)
        }
        if let stateProp = value as? any StatePropertyInstallable {
            stateProp.installState(into: node, slot: stateSlot)
            stateSlot += 1
        } else if environmentProperty == nil, var property = value as? any DynamicProperty {
            // An app's own wrapper, made of the ones above. Their storage is shared by reference,
            // so updating this copy updates the view's.
            installOpenedDynamic(property, into: node, slot: &stateSlot, environment: environment, found: &found)
            property.update()
        }
    }

    private static func installOpenedDynamic<T: DynamicProperty>(
        _ property: T,
        into node: ViewNode,
        slot stateSlot: inout Int,
        environment: EnvironmentValues,
        found: inout [any EnvironmentPropertyInstallable]
    ) {
        install(of: property, into: node, slot: &stateSlot, environment: environment, found: &found)
    }
}

@MainActor
private protocol _OptionalDynamicProperty {
    static var optionalFieldInstaller: DynamicPropertyLayout.FieldInstaller? { get }
}

extension Optional: _OptionalDynamicProperty {
    fileprivate static var optionalFieldInstaller: DynamicPropertyLayout.FieldInstaller? {
        guard let wrappedInstaller = DynamicPropertyLayout.fieldInstaller(for: Wrapped.self) else { return nil }
        return { ptr, node, stateSlot, environment, found in
            guard let value = ptr.assumingMemoryBound(to: Self.self).pointee else { return }
            withUnsafePointer(to: value) { valuePtr in
                wrappedInstaller(UnsafeRawPointer(valuePtr), node, &stateSlot, environment, &found)
            }
        }
    }
}

// MARK: - The fields of a type, from the Swift runtime

/// The runtime's `_FieldReflectionMetadata`.
private struct FieldMetadata {
    var name: UnsafePointer<CChar>?
    var free: (@convention(c) (UnsafePointer<CChar>?) -> Void)?
    var isStrong = false
    var isVar = false
}

@_silgen_name("swift_EnumCaseName")
private func enumCaseName<T>(_: T) -> UnsafePointer<CChar>?

@_silgen_name("swift_reflectionMirror_recursiveCount")
private func fieldCount(_: Any.Type) -> Int

@_silgen_name("swift_reflectionMirror_recursiveChildMetadata")
private func fieldType(_: Any.Type, index: Int, metadata: UnsafeMutablePointer<FieldMetadata>) -> Any.Type

@_silgen_name("swift_reflectionMirror_recursiveChildOffset")
private func fieldOffset(_: Any.Type, index: Int) -> Int

// MARK: - Property wrappers

// The values of these are on the view's node, which is evaluated when they change.
extension State: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { true }
}
extension StateObject: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { true }
}
extension FocusState: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { true }
}
extension GestureState: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { true }
}
extension Namespace: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { true }
}
extension AccessibilityFocusState: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { true }
}
// The environment is compared by itself.
extension Environment: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { true }
}
extension EnvironmentObject: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { true }
}
extension ScaledMetric: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { value == other.value }
}
extension FocusedObject: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { true }
}
// Who reads one isn't told of a change that can't be seen.
extension FocusedValue: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { keyPath == other.keyPath && Value.self is any Equatable.Type }
}
extension FocusedBinding: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { keyPath == other.keyPath && Value.self is any Equatable.Type }
}
extension ObservedObject: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { wrappedValue === other.wrappedValue }
}

// Who has read it is told of a change where it is from. Without knowing that, what it reads can have changed.
extension Binding: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { origin == other.origin && (origin != nil || SameInputs.areSame(getter, other.getter)) }
}
extension Text.Source: _ComparedInput {
    func isSameInput(as other: Self) -> Bool {
        switch (self, other) {
        case (.localized(let first), .localized(let second)): first == second
        case (.pieces(let first), .pieces(let second)): first == second
        case (.joined(let first), .joined(let second)): SameInputs.areSame(first, second)
        default: false
        }
    }
}
extension EquatableView: _ComparedInput {
    func isSameInput(as other: Self) -> Bool { content == other.content }
}

// MARK: - The environment

/// The values with a key and the objects of an environment.
struct _EnvironmentStorage: _ComparedInput {
    var values: [ObjectIdentifier: Any] = [:]
    var objects: [ObjectIdentifier: AnyObject] = [:]

    func isSameInput(as other: Self) -> Bool {
        guard values.count == other.values.count, objects.count == other.objects.count else { return false }
        if !Self.isOne(objects, other.objects) {
            for (key, object) in objects where other.objects[key] !== object { return false }
        }
        // Nearly always so: an environment is compared at every modifier, and few of those write to it.
        if Self.isOne(values, other.values) { return true }
        for (key, value) in values {
            guard let otherValue = other.values[key],
                  SameInputs.areSame(anything: value, otherValue) else { return false }
        }
        return true
    }

    /// Whether nothing was written to either of two dictionaries since one was copied from the other. (All that a
    /// dictionary has is a reference to what is in it.)
    private static func isOne<Value>(_ first: [ObjectIdentifier: Value], _ second: [ObjectIdentifier: Value]) -> Bool {
        guard MemoryLayout<[ObjectIdentifier: Value]>.size == MemoryLayout<UInt>.size else { return false }
        return withUnsafeBytes(of: first) { first in withUnsafeBytes(of: second) { first.elementsEqual($0) } }
    }
}

extension ModifierContext {
    @MainActor
    func isSame(as other: ModifierContext) -> Bool {
        if storageIdentity == other.storageIdentity { return true }
        return SameInputs.areSame(values, other.values)
    }
}

/// What a view was evaluated with, to leave it alone while that stays the same, and what came of it.
@MainActor
final class _EvaluatedInputs<V: View> {
    let view: V
    let body: V.Body
    /// What was around it when it was last shown.
    var modifiers: ModifierContext
    /// Its properties that get the environment.
    let properties: [any EnvironmentPropertyInstallable]
    /// Whether the values that the body read from the environment still are the same.
    let reads: [@MainActor () -> Bool]

    init(
        view: V, body: V.Body, modifiers: ModifierContext, properties: [any EnvironmentPropertyInstallable], reads: [@MainActor () -> Bool]
    ) {
        (self.view, self.body, self.modifiers, self.properties, self.reads) = (view, body, modifiers, properties, reads)
    }

    /// Gives the environment to the view. False if the body would be another one with it.
    func follow(_ environment: EnvironmentValues) -> Bool {
        let wasRead = WindowSize.wasRead
        defer { WindowSize.wasRead = wasRead }
        return properties.allSatisfy { $0.follow(environment) } && reads.allSatisfy { $0() }
    }
}

/// A view that always shows the same with the same properties, environment and modifiers, unless its node is marked as dirty.
protocol _CacheableBuiltinView: _BuiltinView {}

@MainActor
class _AnyShownBuiltin {}

/// The view that a node shows, to leave it and all in it alone while the next one is the same.
@MainActor
final class _ShownBuiltin<V: View>: _AnyShownBuiltin {
    let view: V
    init(_ view: V) { self.view = view }
}

extension EmptyView: _CacheableBuiltinView {}
extension TupleView: _CacheableBuiltinView {}
extension _ConditionalView: _CacheableBuiltinView {}
extension _OptionalView: _CacheableBuiltinView {}
extension Group: _CacheableBuiltinView {}
extension VStack: _CacheableBuiltinView {}
extension HStack: _CacheableBuiltinView {}
extension ZStack: _CacheableBuiltinView {}
extension ScrollView: _CacheableBuiltinView {}
extension Grid: _CacheableBuiltinView {}
extension GridRow: _CacheableBuiltinView {}
extension _ModifierView: _CacheableBuiltinView {}
extension _EnvironmentModifierView: _CacheableBuiltinView {}
extension _ExplicitIDView: _CacheableBuiltinView {}
extension Text: _CacheableBuiltinView {}
extension Image: _CacheableBuiltinView {}
extension Divider: _CacheableBuiltinView {}
extension Spacer: _CacheableBuiltinView {}
extension Color: _CacheableBuiltinView {}
extension Rectangle: _CacheableBuiltinView {}
extension RoundedRectangle: _CacheableBuiltinView {}
extension Circle: _CacheableBuiltinView {}
extension Capsule: _CacheableBuiltinView {}
extension Ellipse: _CacheableBuiltinView {}
