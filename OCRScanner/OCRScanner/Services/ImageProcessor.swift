import Vision
import CoreImage
import UIKit

final class ImageProcessor {
    private let ciContext = CIContext()

    /// Detects most confident rectangle and applies perspective correction + enhancement
    func autoCropAndCorrect(_ image: UIImage) async -> UIImage {
        guard let cg = image.cgImage else { return image }
        let request = VNDetectRectanglesRequest()
        request.minimumAspectRatio = 0.2
        request.maximumAspectRatio = 1.0
        request.minimumConfidence = 0.5
        request.maximumObservations = 1

        let handler = VNImageRequestHandler(cgImage: cg, orientation: CGImagePropertyOrientation(image.imageOrientation))
        try? handler.perform([request])
        if let rect = request.results?.first as? VNRectangleObservation {
            return perspectiveCorrect(image, rect: rect)
        }
        return enhance(image)
    }

    private func perspectiveCorrect(_ image: UIImage, rect: VNRectangleObservation) -> UIImage {
        guard let cg = image.cgImage else { return image }
        let ci = CIImage(cgImage: cg)
        let output = CIFilter(name: "CIPerspectiveCorrection", parameters: [
            "inputTopLeft": CIVector(cgPoint: rect.topLeft.applying(to: ci.extent)),
            "inputTopRight": CIVector(cgPoint: rect.topRight.applying(to: ci.extent)),
            "inputBottomLeft": CIVector(cgPoint: rect.bottomLeft.applying(to: ci.extent)),
            "inputBottomRight": CIVector(cgPoint: rect.bottomRight.applying(to: ci.extent))
        ])?.outputImage ?? ci
        return renderEnhance(output)
    }

    private func enhance(_ image: UIImage) -> UIImage {
        guard let cg = image.cgImage else { return image }
        return renderEnhance(CIImage(cgImage: cg))
    }

    private func renderEnhance(_ input: CIImage) -> UIImage {
        let enhanced = input
            .applyingFilter("CIColorControls", parameters: [
                kCIInputContrastKey: 1.2, kCIInputSaturationKey: 0.0
            ])
            .applyingFilter("CIUnsharpMask", parameters: [
                kCIInputRadiusKey: 1.8, kCIInputIntensityKey: 0.8
            ])
        if let out = ciContext.createCGImage(enhanced, from: enhanced.extent) {
            return UIImage(cgImage: out)
        }
        return UIImage(ciImage: input)
    }
}

private extension CGPoint {
    func applying(to rect: CGRect) -> CGPoint {
        CGPoint(x: self.x * rect.size.width + rect.origin.x,
                y: (1 - self.y) * rect.size.height + rect.origin.y)
    }
}

extension CGImagePropertyOrientation {
    init(_ ui: UIImage.Orientation) {
        switch ui {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
