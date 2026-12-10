import SwiftUI

struct FamilyPhotoViewer: View {
    @ObservedObject var library: MediaLibraryModel
    @State private var selectedID: String
    @State private var loaded: (id: String, image: UIImage?)?
    @Environment(\.dismiss) private var dismiss

    init(library: MediaLibraryModel, initialID: String) {
        self.library = library
        _selectedID = State(initialValue: initialID)
    }

    private var photos: [FamilyMedia] { library.items.filter { $0.kind == "photo" } }
    private var index: Int? { photos.firstIndex { $0.id == selectedID } }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                if #available(iOS 27.1, *), !proxy.reservedRegions(kind: .division).isEmpty {
                    ArrangementView { picture } secondary: {
                        GeometryReader { pane in
                            ScrollView {
                                VStack(spacing: 12) {
                                    if let item = photos.first(where: { $0.id == selectedID }) {
                                        Text("In your collection").font(.title2.bold())
                                        if let date = Dates.instant(item.createdAt) {
                                            Text("Added \(date.formatted(date: .abbreviated, time: .omitted))")
                                        }
                                        Text("\(item.width) × \(item.height) pixels").font(.subheadline)
                                    }
                                    controls
                                }.padding().frame(maxWidth: .infinity, minHeight: pane.size.height)
                            }.scrollBounceBehavior(.basedOnSize)
                        }
                    }.arrangementViewStyle(.split)
                } else {
                    VStack(spacing: 0) { picture; controls }
                }
            }
            .background(Brand.instrument).foregroundStyle(.white)
            .navigationTitle("Family photo").navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Brand.instrument, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .tint(.white)
        .privacySensitive()
        .task(id: selectedID) {
            let id = selectedID
            guard index != nil else { return }
            let image = await library.image(id, maxPixelSize: 1920)
            if !Task.isCancelled && selectedID == id { loaded = (id, image) }
        }
        .onChange(of: index) { _, newValue in if newValue == nil { dismiss() } }
    }

    private var picture: some View {
        ZStack {
            if index == nil {
                Text("Photo no longer available")
            } else if let loaded, loaded.id == selectedID {
                if let image = loaded.image {
                    Image(uiImage: image).resizable().scaledToFit().accessibilityLabel("Family photo")
                } else { ContentUnavailableView("Preview unavailable", systemImage: "photo") }
            } else { ProgressView("Loading photo…").tint(.white) }
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder private var controls: some View {
        if let index {
            let collection = photos
            HStack(spacing: 12) {
                Button { selectedID = collection[index - 1].id } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
                    .disabled(index == 0).accessibilityLabel("Previous photo")
                Text("\(index + 1) of \(collection.count)").font(.headline).monospacedDigit()
                Button { selectedID = collection[index + 1].id } label: { Image(systemName: "chevron.right").frame(width: 44, height: 44) }
                    .disabled(index + 1 >= collection.count).accessibilityLabel("Next photo")
            }.tint(.white).padding(.vertical, 8).frame(maxWidth: .infinity)
        }
    }
}
