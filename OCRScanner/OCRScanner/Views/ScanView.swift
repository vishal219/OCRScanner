import SwiftUI
import PhotosUI

struct ScanView: View {
    @StateObject private var vm = ScanViewModel()
    @State private var showCamera = false
    @State private var photoItem: PhotosPickerItem?

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                if let img = vm.processedImage ?? vm.selectedImage {
                    Image(uiImage: img)
                        .resizable().scaledToFit()
                        .frame(maxHeight: 280)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.secondary.opacity(0.2)))
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "doc.viewfinder").font(.system(size: 48))
                        Text("Upload or capture a bill to begin").foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 220)
                    .background(RoundedRectangle(cornerRadius: 16).fill(.secondary.opacity(0.05)))
                }

                HStack {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label("Upload", systemImage: "photo").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .onChange(of: photoItem) { _, newVal in
                        guard let item = newVal else { return }
                        Task {
                            if let data = try? await item.loadTransferable(type: Data.self),
                               let img = UIImage(data: data) { vm.setImage(img) }
                        }
                    }

                    Button { showCamera = true } label: {
                        Label("Capture", systemImage: "camera").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .sheet(isPresented: $showCamera) {
                        CameraView { image in vm.setImage(image) }
                    }
                }

                Button(action: { Task { await vm.preprocessAndScan() } }) {
                    Label("Scan Bill", systemImage: "document.text.magnifyingglass").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(vm.selectedImage == nil || vm.isScanning)

                if let r = vm.result { ResultsCardView(result: r) }
                if let err = vm.errorMessage { Text(err).foregroundStyle(.red) }

                Spacer()
            }
            .padding()
            .navigationTitle("Smart Bill OCR")
        }
    }
}
