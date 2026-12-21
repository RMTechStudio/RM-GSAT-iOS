import SwiftUI

@main
struct RMGSATApp: App {
    @StateObject private var store = Store()
    var body: some Scene {
        WindowGroup { ContentView().environmentObject(store).tint(.primary) }
    }
}
