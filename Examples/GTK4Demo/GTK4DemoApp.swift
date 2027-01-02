#if os(Linux)
import DropInSwiftUISample
import TepGTK

/// Launches the unmodified `import SwiftUI` `DropInSampleView` inside a real
/// GNOME / GTK4 + libadwaita desktop window (`AdwApplicationWindow`).
///
/// Run on Linux with:
/// ```bash
/// swift run GTK4Demo
/// ```
@main
@MainActor
struct GTK4DemoMain {
    static func main() {
        let host = GTK4AppHost(
            applicationID: "org.tepui.Demo",
            title: "TepUI Drop-In SwiftUI Demo",
            defaultWidth: 1024,
            defaultHeight: 700
        )
        _ = host.run {
            DropInSampleView()
        }
    }
}
#else
/// For those that build the whole package for another system.
@main
enum GTK4DemoApp {
    static func main() { print("GTK4Demo runs on Linux.") }
}
#endif
