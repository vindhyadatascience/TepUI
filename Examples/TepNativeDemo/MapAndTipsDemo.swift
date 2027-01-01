#if os(Windows)
import Foundation
import TepCore
import TepCoreLocation
import TepMapKit
import TepTipKit
import TepWinUI

private struct ListTip: Tip {
    var title: Text { Text(verbatim: "Hold to sort") }
    var message: Text? { Text(verbatim: "Then drag a row to its place.") }
    var image: Image? { Image(systemName: "star") }
}

private struct ButtonTip: Tip {
    var title: Text { Text(verbatim: "There is more") }
    var actions: [Action] { Action(id: "learn", title: "Learn") }
}

/// A map whose tiles are a file, so that no server is asked, and tips. All of it is drawn with ordinary views.
public struct TepMapAndTipsDemoView: View {
    @State private var position = MapCameraPosition.region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 10, longitude: 20), latitudinalMeters: 130_000, longitudinalMeters: 130_000))
    @State private var chosen: String?
    @State private var east = 20.0
    @State private var distance = 0.0
    @State private var farthest = 0.0
    @State private var tiles: MapTileSource?
    @State private var asksForMore = false
    @State private var action = "none"

    public init() {}

    public var body: some View {
        HStack(alignment: .top, spacing: 20) {
            VStack(alignment: .leading) {
                Text(verbatim: "marker \(chosen ?? "none"), \(east > 20.1 ? "moved" : "still"), \(distance < farthest * 0.7 ? "near" : "far")")
                if let tiles {
                    Map(position: $position, selection: $chosen) {
                        Marker("Falls", coordinate: CLLocationCoordinate2D(latitude: 10, longitude: 20)).tint(Color(red: 0, green: 0, blue: 1)).tag("falls")
                    }
                    .onMapCameraChange {
                        east = $0.camera.centerCoordinate.longitude
                        distance = $0.camera.distance
                        if farthest == 0 { farthest = distance }
                    }
                    .mapControls { MapZoomStepper() }
                    .mapTileSource(tiles)
                    .frame(width: 300, height: 300)
                    .accessibilityIdentifier("map")
                }
            }
            VStack(alignment: .leading, spacing: 16) {
                TipView(ListTip(), arrowEdge: .bottom).frame(width: 300)
                Text(verbatim: "tip \(ListTip().status == .invalidated(.tipClosed) ? "closed" : "open"), action \(action)")
                Button("Show the other") { asksForMore = true }
                    .popoverTip(asksForMore ? ButtonTip() : nil) {
                        action = $0.id
                        ButtonTip().invalidate(reason: .actionPerformed)
                    }
            }
        }
        .padding(20)
        .task {
            try? Tips.resetDatastore()
            try? Tips.configure()
            let cyan = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGNg+P8fAAMBAf+2EqLVAAAAAElFTkSuQmCC"
            let file = FileManager.default.temporaryDirectory.appendingPathComponent("tepui-demo-tile.png")
            try? Data(base64Encoded: cyan)?.write(to: file)
            tiles = MapTileSource(urlTemplate: file.absoluteString, credit: "© Test maps", creditURL: URL(string: "https://example.com"))
        }
    }
}

@_cdecl("tepui_demo_create_winui_mapandtips_session")
public func tepui_demo_create_winui_mapandtips_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepMapAndTipsDemoView() }
    } ?? 0
}
#endif
