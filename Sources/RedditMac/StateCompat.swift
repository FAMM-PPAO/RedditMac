import SwiftUI

/// The SwiftUI `State` property wrapper, used without the `@State` macro.
///
/// Since the macOS 27 SDK, `@State` resolves to a macro whose implementation
/// (SwiftUIMacros) ships only with full Xcode, so `swift build` with the
/// Command Line Tools alone fails. Naming the wrapper type through this alias
/// keeps the classic property-wrapper behaviour and builds with either.
typealias ViewState = SwiftUI.State
