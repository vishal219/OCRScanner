import Vision
import UIKit

final class OCRService {
    enum Mode { case accurate, fast }

    func recognizeText(in image: UIImage, mode: Mode = .accurate) async throws -> String {
        guard let cg = image.cgImage else { return "" }
        let request = VNRecognizeTextRequest()
        if #available(iOS 17.0, *) {
           // request.recognitionRevision = VNRecognizeTextRequestRevision3
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = ["en-US"]
        } else {
            request.recognitionLevel = (mode == .accurate) ? .accurate : .fast
            request.usesLanguageCorrection = true
        }
        request.minimumTextHeight = 0.01
        let handler = VNImageRequestHandler(cgImage: cg, orientation: CGImagePropertyOrientation(image.imageOrientation))
        try handler.perform([request])
        let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
        return lines.joined(separator: "\n")
    }
}
