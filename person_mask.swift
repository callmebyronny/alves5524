// Cuts the person out of the photo with Apple's Vision framework (macOS only, runs locally).
// Usage: swift person_mask.swift assets/portrait.jpg assets/portrait_mask.png
// ascii_portrait.py picks up the mask automatically when it exists.
import AppKit
import CoreImage
import Vision

let args = CommandLine.arguments
guard args.count == 3, let image = CIImage(contentsOf: URL(fileURLWithPath: args[1])) else {
    FileHandle.standardError.write("usage: swift person_mask.swift <photo> <mask.png>\n".data(using: .utf8)!)
    exit(1)
}
let request = VNGeneratePersonSegmentationRequest()
request.qualityLevel = .accurate
request.outputPixelFormat = kCVPixelFormatType_OneComponent8
try VNImageRequestHandler(ciImage: image).perform([request])
guard let buffer = request.results?.first?.pixelBuffer else {
    FileHandle.standardError.write("no person found\n".data(using: .utf8)!)
    exit(1)
}
var mask = CIImage(cvPixelBuffer: buffer)
mask = mask.transformed(by: CGAffineTransform(scaleX: image.extent.width / mask.extent.width,
                                              y: image.extent.height / mask.extent.height))
let ctx = CIContext()
try ctx.writePNGRepresentation(of: mask, to: URL(fileURLWithPath: args[2]),
                               format: .L8, colorSpace: CGColorSpaceCreateDeviceGray())
print("wrote \(args[2])")
