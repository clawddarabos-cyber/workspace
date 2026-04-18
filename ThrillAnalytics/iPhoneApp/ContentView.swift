import SwiftUI

struct ContentView: View {
    @StateObject private var library = SessionLibrary()

    var body: some View {
        NavigationStack {
            List {
                if let statusText = library.statusText {
                    Section {
                        Text(statusText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Sessions") {
                    ForEach(library.sessions) { session in
                        NavigationLink {
                            SessionDetailView(session: session)
                        } label: {
                            SessionListRow(session: session)
                        }
                    }
                }
            }
            .navigationTitle("Thrill Analytics")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Refresh") {
                        library.refresh()
                    }
                }
            }
        }
        .task {
            library.refresh()
        }
        .refreshable {
            library.refresh()
        }
        .onReceive(NotificationCenter.default.publisher(for: .didImportRideSession)) { _ in
            library.refresh()
        }
    }
}

#Preview {
    ContentView()
}
