import AppKit
import WebKit

guard CommandLine.arguments.count == 3 else {
    print("Usage: swift render-icon.swift <input.svg> <output.png>")
    exit(1)
}

let size = 1024
let svg = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
let output = URL(fileURLWithPath: CommandLine.arguments[2])

@MainActor
final class Renderer: NSObject, WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        webView.takeSnapshot(with: nil) { image, error in
            guard let image else { fatalError("Cannot render icon: \(String(describing: error))") }
            let bitmap = NSBitmapImageRep(
                bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
                bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
            )!
            NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
            image.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
            try! bitmap.representation(using: .png, properties: [:])!.write(to: output)
            exit(0)
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        fatalError("Cannot load icon: \(error)")
    }
}

MainActor.assumeIsolated {
    let renderer = Renderer()
    let webView = WKWebView(frame: NSRect(x: 0, y: 0, width: size, height: size))
    webView.setValue(false, forKey: "drawsBackground")
    webView.navigationDelegate = renderer
    webView.loadHTMLString("<style>body{margin:0}svg{display:block}</style>\(svg)", baseURL: nil)
    NSApplication.shared.setActivationPolicy(.prohibited)
    NSApplication.shared.run()
}
