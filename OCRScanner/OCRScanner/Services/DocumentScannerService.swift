import VisionKit
import UIKit

protocol DocumentScannerDelegate: AnyObject {
    func documentScanner(didFinish images: [UIImage])
}

final class DocumentScannerService: NSObject, VNDocumentCameraViewControllerDelegate {
    weak var delegate: DocumentScannerDelegate?

    func makeScanner() -> VNDocumentCameraViewController {
        let vc = VNDocumentCameraViewController()
        vc.delegate = self
        return vc
    }

    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
        var images: [UIImage] = []
        for i in 0..<scan.pageCount { images.append(scan.imageOfPage(at: i)) }
        delegate?.documentScanner(didFinish: images)
    }
    func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {}
    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {}
}
