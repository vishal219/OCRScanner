import SwiftUI

@MainActor
final class ScanViewModel: ObservableObject {
    @Published var selectedImage: UIImage?
    @Published var processedImage: UIImage?
    @Published var isScanning = false
    @Published var result: BillData?
    @Published var errorMessage: String?

    private let processor = ImageProcessor()
    private let ocr = OCRService()
    private let extractor = TextExtractor()

    func setImage(_ image: UIImage) { self.selectedImage = image }

    func preprocessAndScan() async {
        guard let img = selectedImage else { return }
        isScanning = true; defer { isScanning = false }
        let corrected = await processor.autoCropAndCorrect(img)
        self.processedImage = corrected
        do {
            let text = try await ocr.recognizeText(in: corrected, mode: .accurate)
            let data = extractor.extract(from: text)
            self.result = data
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
}
