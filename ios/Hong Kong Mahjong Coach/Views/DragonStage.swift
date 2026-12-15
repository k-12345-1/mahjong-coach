import SwiftUI
import WebKit

/* The dragon on the hero is not a picture of a dragon. It is a sculpt in a scene of its
   own, steered about by its own code: it picks a spot it can reach on one gentle arc,
   looks that way for a moment before it commits, leans into the turn, and bends along
   its spine as it goes. None of that survives being traced onto a flat image, which is
   what this used to be.

   So the app carries the same page the site carries, rather than imitating it. The
   swimming here is the swimming there, because it is the same file: the sculpt and its
   paint are inline in the page, and three.js sits beside it in the bundle, so nothing is
   fetched over the network to draw it. */

/// Hands the bundled dragon out to the web view.
///
/// A page loaded from `file://` may not load ES modules -- the web view gives it an
/// opaque origin and the imports are refused -- and the page is nothing but modules. So
/// it is given a scheme of its own and served out of the bundle.
final class DragonFiles: NSObject, WKURLSchemeHandler {
    static let scheme = "mahjong-dragon"

    /* The page asks for its modules by the paths three.js uses -- addons/loaders/... and
       so on -- but Xcode copies a folder of web files into the bundle without promising
       to keep the folders. So a request is answered by the file's own name, which is
       unique across the ten of them, looked for in the dragon folder first and then
       wherever the bundle has put it. The extension has to be one of the three the page
       is made of, so a made-up path cannot reach anything else that is in there. */
    private static func file(for url: URL) -> URL? {
        let name = (url.lastPathComponent as NSString)
        let ext = name.pathExtension, stem = name.deletingPathExtension
        guard ["html", "js", "wasm"].contains(ext), !stem.isEmpty else { return nil }
        return Bundle.main.url(forResource: stem, withExtension: ext, subdirectory: "dragon")
            ?? Bundle.main.url(forResource: stem, withExtension: ext)
    }

    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url, let file = Self.file(for: url),
              let data = try? Data(contentsOf: file) else {
            task.didFailWithError(URLError(.fileDoesNotExist)); return
        }
        /* the web view refuses a module served as anything but a script, and the draco
           decoder will not stream unless it arrives as wasm */
        let mime = switch file.pathExtension {
        case "html": "text/html"
        case "js": "text/javascript"
        case "wasm": "application/wasm"
        default: "application/octet-stream"
        }
        task.didReceive(URLResponse(url: url, mimeType: mime,
                                    expectedContentLength: data.count, textEncodingName: "utf-8"))
        task.didReceive(data)
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}

/// The site's own dragon, on the hero, carried the way the site carries it.
struct DragonStage: UIViewRepresentable {
    /// the wordmark as a picture, so the scene can put the dragon behind the letters
    var mask: String?

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(DragonFiles(), forURLScheme: DragonFiles.scheme)
        let web = WKWebView(frame: .zero, configuration: config)
        /* The lacquer shows through: the scene draws on an alpha canvas and the page
           under it is transparent, so only the dragon is added to what is already there. */
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.backgroundColor = .clear
        web.scrollView.isScrollEnabled = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        /* Decorative. The site says the same of its frame: one that answered the pointer
           would swallow a drag across the hero. */
        web.isUserInteractionEnabled = false
        let url = URL(string: "\(DragonFiles.scheme)://dragon/hero.html")!
        web.load(URLRequest(url: url))
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        /* The letters are drawn after the view is up, and again whenever they change
           size, so the mask arrives separately from the page and may arrive twice. */
        guard let mask, mask != context.coordinator.sent else { return }
        context.coordinator.sent = mask
        let js = "window.__heroMaskSet && window.__heroMaskSet(\(jsString(mask)))"
        web.evaluateJavaScript(js)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator { var sent: String? }

    /// the picture is a data URL, which is long but plain; quote it as a JS string
    private func jsString(_ s: String) -> String {
        "\"" + s.replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "\"", with: "\\\"") + "\""
    }
}
