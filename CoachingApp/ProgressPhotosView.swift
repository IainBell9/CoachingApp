import SwiftUI
import PhotosUI

// MARK: - Model

struct WeeklyPhotos: Identifiable, Codable {
    var id: UUID
    var week: Int
    var date: Date
    var frontPhotoPath: String?
    var backPhotoPath: String?
    var notes: String

    init(id: UUID = UUID(), week: Int, date: Date = Date(), frontPhotoPath: String? = nil, backPhotoPath: String? = nil, notes: String = "") {
        self.id = id; self.week = week; self.date = date
        self.frontPhotoPath = frontPhotoPath; self.backPhotoPath = backPhotoPath; self.notes = notes
    }
}

// MARK: - Photo Storage Helper

class PhotoStorage {
    // Always resolve the current documents directory fresh — never store the full path
    static func documentsURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static func save(image: UIImage, filename: String) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        let url = documentsURL().appendingPathComponent(filename)
        do {
            try data.write(to: url, options: .atomic)
            return filename // Store ONLY the filename, not the full path
        } catch {
            return nil
        }
    }

    // Accepts filename only — resolves full path at runtime
    static func load(filename: String) -> UIImage? {
        let url = documentsURL().appendingPathComponent(filename)
        return UIImage(contentsOfFile: url.path)
    }

    static func delete(filename: String) {
        let url = documentsURL().appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)
    }
}

// MARK: - Main View

struct ProgressPhotosView: View {
    @EnvironmentObject var store: DataStore
    @State private var showingUploadSheet = false
    @State private var selectedEntry: WeeklyPhotos? = nil
    @State private var viewingPhoto: UIImage? = nil

    var sortedEntries: [WeeklyPhotos] {
        store.weeklyPhotos.sorted { $0.week < $1.week }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {

                    if store.weeklyPhotos.isEmpty {
                        EmptyPhotosState()
                    } else {
                        // Latest comparison card
                        if sortedEntries.count >= 2 {
                            ComparisonCard(
                                first: sortedEntries.first!,
                                latest: sortedEntries.last!
                            )
                        }

                        // All entries
                        VStack(alignment: .leading, spacing: 12) {
                            Text("All Check-ins")
                                .font(.title3).bold()
                                .padding(.horizontal)

                            ForEach(sortedEntries.reversed()) { entry in
                                PhotoEntryCard(entry: entry, onTapPhoto: { img in
                                    viewingPhoto = img
                                })
                                .onTapGesture {
                                    selectedEntry = entry
                                    showingUploadSheet = true
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Progress Photos")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        selectedEntry = nil
                        showingUploadSheet = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus.circle.fill")
                            Text("New Check-in")
                        }
                        .font(.subheadline).bold()
                        .foregroundColor(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingUploadSheet) {
                PhotoUploadSheet(existingEntry: selectedEntry)
                    .environmentObject(store)
            }
            .fullScreenCover(item: $viewingPhoto.toIdentifiable()) { identifiable in
                PhotoFullScreenView(image: identifiable.value) {
                    viewingPhoto = nil
                }
            }
        }
    }
}

// MARK: - Empty State

struct EmptyPhotosState: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 40)
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.15))
                    .frame(width: 120, height: 120)
                Image(systemName: "camera.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
            }
            Text("No Progress Photos Yet")
                .font(.title2).bold()
            Text("Tap \"New Check-in\" each week to log your front and back photos and track your visual progress over time.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Spacer(minLength: 40)
        }
    }
}

// MARK: - Comparison Card (first vs latest)

struct ComparisonCard: View {
    let first: WeeklyPhotos
    let latest: WeeklyPhotos

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "arrow.left.arrow.right.circle.fill").foregroundColor(.blue)
                Text("Before vs Now").font(.headline)
            }

            HStack(spacing: 12) {
                ComparisonColumn(label: "Week \(first.week) — Before", entry: first)
                ComparisonColumn(label: "Week \(latest.week) — Now", entry: latest)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.blue.opacity(0.4), lineWidth: 1.5))
    }
}

struct ComparisonColumn: View {
    let label: String
    let entry: WeeklyPhotos

    var frontImage: UIImage? { entry.frontPhotoPath.flatMap { PhotoStorage.load(filename: $0) } }

    var body: some View {
        VStack(spacing: 6) {
            Text(label).font(.caption).foregroundColor(.secondary).multilineTextAlignment(.center)
            if let img = frontImage {
                Image(uiImage: img)
                    .resizable().scaledToFill()
                    .frame(height: 160)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.blue.opacity(0.08))
                    .frame(height: 160)
                    .overlay(Image(systemName: "photo").foregroundColor(.blue.opacity(0.4)))
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Photo Entry Card

struct PhotoEntryCard: View {
    let entry: WeeklyPhotos
    let onTapPhoto: (UIImage) -> Void

    var frontImage: UIImage? { entry.frontPhotoPath.flatMap { PhotoStorage.load(filename: $0) } }
    var backImage: UIImage? { entry.backPhotoPath.flatMap { PhotoStorage.load(filename: $0) } }

    var dateString: String {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy"; return f.string(from: entry.date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Week \(entry.week)").font(.headline)
                    Text(dateString).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "pencil.circle").foregroundColor(.blue)
            }

            // Photos row
            HStack(spacing: 10) {
                PhotoThumbnail(image: frontImage, label: "Front") { img in onTapPhoto(img) }
                PhotoThumbnail(image: backImage, label: "Back") { img in onTapPhoto(img) }
            }

            if !entry.notes.isEmpty {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "note.text").font(.caption).foregroundColor(.blue)
                    Text(entry.notes).font(.caption).foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.blue.opacity(0.2), lineWidth: 1))
    }
}

struct PhotoThumbnail: View {
    let image: UIImage?
    let label: String
    let onTap: (UIImage) -> Void

    var body: some View {
        VStack(spacing: 4) {
            Group {
                if let img = image {
                    Image(uiImage: img)
                        .resizable().scaledToFill()
                        .frame(height: 130)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .onTapGesture { onTap(img) }
                } else {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.blue.opacity(0.07))
                        .frame(height: 130)
                        .overlay(
                            VStack(spacing: 4) {
                                Image(systemName: "photo.badge.plus").font(.title2).foregroundColor(.blue.opacity(0.4))
                                Text("No photo").font(.caption2).foregroundColor(.secondary)
                            }
                        )
                }
            }
            Text(label).font(.caption2).bold().foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Photo Upload Sheet

struct PhotoUploadSheet: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss

    var existingEntry: WeeklyPhotos?

    @State private var week: Int = 1
    @State private var notes: String = ""
    @State private var frontItem: PhotosPickerItem? = nil
    @State private var backItem: PhotosPickerItem? = nil
    @State private var frontImage: UIImage? = nil
    @State private var backImage: UIImage? = nil
    @State private var isSaving = false

    private let entryID: UUID

    init(existingEntry: WeeklyPhotos?) {
        self.existingEntry = existingEntry
        self.entryID = existingEntry?.id ?? UUID()
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {

                    // Week selector
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Week Number", systemImage: "calendar").font(.headline).foregroundColor(.blue)
                        Stepper("Week \(week)", value: $week, in: 1...52)
                            .padding()
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(10)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(14)

                    // Front photo
                    PhotoPickerSection(
                        title: "Front Photo",
                        icon: "person.fill",
                        image: $frontImage,
                        pickerItem: $frontItem
                    )

                    // Back photo
                    PhotoPickerSection(
                        title: "Back Photo",
                        icon: "person.fill.viewfinder",
                        image: $backImage,
                        pickerItem: $backItem
                    )

                    // Notes
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Notes (optional)", systemImage: "note.text").font(.headline).foregroundColor(.blue)
                        ZStack(alignment: .topLeading) {
                            if notes.isEmpty {
                                Text("e.g. Feeling leaner, waist down 1cm...").foregroundColor(.secondary.opacity(0.5)).padding(8)
                            }
                            TextEditor(text: $notes)
                                .frame(minHeight: 80)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.3)))
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(14)

                    // Delete button if editing
                    if existingEntry != nil {
                        Button(role: .destructive) {
                            deleteEntry()
                        } label: {
                            Label("Delete This Check-in", systemImage: "trash")
                                .frame(maxWidth: .infinity).padding()
                                .background(Color.red.opacity(0.1)).foregroundColor(.red)
                                .cornerRadius(12)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(existingEntry == nil ? "New Check-in" : "Edit Check-in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isSaving ? "Saving..." : "Save") { saveEntry() }
                        .bold().disabled(isSaving)
                }
            }
            .onAppear(perform: loadExisting)
        }
    }

    func loadExisting() {
        guard let entry = existingEntry else {
            week = store.nextPhotoWeek
            return
        }
        week = entry.week
        notes = entry.notes
        if let path = entry.frontPhotoPath { frontImage = PhotoStorage.load(filename: path) }
        if let path = entry.backPhotoPath { backImage = PhotoStorage.load(filename: path) }
    }

    func saveEntry() {
        isSaving = true
        var frontPath = existingEntry?.frontPhotoPath
        var backPath = existingEntry?.backPhotoPath

        if let img = frontImage {
            frontPath = PhotoStorage.save(image: img, filename: "\(entryID)_front.jpg")
        }
        if let img = backImage {
            backPath = PhotoStorage.save(image: img, filename: "\(entryID)_back.jpg")
        }

        let entry = WeeklyPhotos(id: entryID, week: week, date: existingEntry?.date ?? Date(),
                                  frontPhotoPath: frontPath, backPhotoPath: backPath, notes: notes)

        if let idx = store.weeklyPhotos.firstIndex(where: { $0.id == entryID }) {
            store.weeklyPhotos[idx] = entry
        } else {
            store.weeklyPhotos.append(entry)
        }
        store.save()
        isSaving = false
        dismiss()
    }

    func deleteEntry() {
        if let entry = existingEntry {
            if let path = entry.frontPhotoPath { PhotoStorage.delete(filename: path) }
            if let path = entry.backPhotoPath { PhotoStorage.delete(filename: path) }
            store.weeklyPhotos.removeAll { $0.id == entry.id }
            store.save()
        }
        dismiss()
    }
}

// MARK: - Photo Picker Section

struct PhotoPickerSection: View {
    let title: String
    let icon: String
    @Binding var image: UIImage?
    @Binding var pickerItem: PhotosPickerItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon).font(.headline).foregroundColor(.blue)

            PhotosPicker(selection: $pickerItem, matching: .images) {
                ZStack {
                    if let img = image {
                        Image(uiImage: img)
                            .resizable().scaledToFill()
                            .frame(maxWidth: .infinity).frame(height: 220)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.blue.opacity(0.08))
                            .frame(maxWidth: .infinity).frame(height: 220)
                            .overlay(
                                VStack(spacing: 10) {
                                    Image(systemName: "camera.fill").font(.system(size: 36)).foregroundColor(.blue)
                                    Text("Tap to select photo").font(.subheadline).foregroundColor(.blue)
                                }
                            )
                    }

                    // Edit overlay if photo exists
                    if image != nil {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Label("Change", systemImage: "pencil")
                                    .font(.caption).bold()
                                    .padding(.horizontal, 10).padding(.vertical, 5)
                                    .background(.ultraThinMaterial)
                                    .clipShape(Capsule())
                                    .padding(10)
                            }
                        }
                    }
                }
            }
            .onChange(of: pickerItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        await MainActor.run { image = uiImage }
                    }
                }
            }

            if image != nil {
                Button(role: .destructive) { image = nil; pickerItem = nil } label: {
                    Label("Remove Photo", systemImage: "trash")
                        .font(.caption).foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(14)
    }
}

// MARK: - Full Screen Photo View

struct PhotoFullScreenView: View {
    let image: UIImage
    let onDismiss: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            Image(uiImage: image)
                .resizable().scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title).foregroundColor(.white.opacity(0.8))
                    .padding()
            }
        }
    }
}

// MARK: - Identifiable wrapper for optional UIImage

struct IdentifiableImage: Identifiable {
    let id = UUID()
    let value: UIImage
}

extension Optional where Wrapped == UIImage {
    func toIdentifiable() -> Binding<IdentifiableImage?> {
        fatalError("Use the extension on Binding instead")
    }
}

extension Binding where Value == UIImage? {
    func toIdentifiable() -> Binding<IdentifiableImage?> {
        Binding<IdentifiableImage?>(
            get: { self.wrappedValue.map { IdentifiableImage(value: $0) } },
            set: { self.wrappedValue = $0?.value }
        )
    }
}
