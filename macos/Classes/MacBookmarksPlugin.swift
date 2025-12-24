import Cocoa
import FlutterMacOS

public class MacBookmarksPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "mauro/mac_bookmarks", binaryMessenger: registrar.messenger)
        let instance = MacBookmarksPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    /// We store all resolved Urls by their absolute path,
    /// because `startAccessingSecurityScopedResource` requires
    /// the same URL instance, not just an arbitrary file URL.
    private var resolvedUrls: [String: URL] = [:];
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? Dictionary<String, Any> else {
            result(FlutterError(code: "InvalidArguments", message: "Invalid arguments, expected dictionary.", details: nil))
            return
        }
        
        switch call.method {
        case "bookmarkData":
            guard let filePath = args["file"] as? String else {
                result(FlutterError(code: "InvalidArguments", message: "expected file argument to be string.", details: nil))
                return
            }
            let url = URL(fileURLWithPath: filePath)
            print("need bookmark for \(url)")
            // create app scope security bookmark.
            do {
                let data = try url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
                result(data.base64EncodedString())
            } catch {
                result(FlutterError(code: "UnexpectedError", message: "Error while creating bookmark \(error) for \(url)", details: nil))
            }
        case "URLByResolvingBookmarkData":
            guard let bookmark64 = args["bookmark"] as? String,
                  let bookmark = Data.init(base64Encoded: bookmark64) else {
                result(FlutterError(code: "InvalidArguments", message: "expected bookmark argument to be string.", details: nil))
                return
            }
            do {
                var isStale: Bool = false
                let url = try URL(resolvingBookmarkData: bookmark, options: .withSecurityScope, bookmarkDataIsStale: &isStale)
                print("resolved bookmark to: \(url) (\(isStale))")
                if (url.isFileURL) {
                    resolvedUrls[url.path] = url
                    if isStale{
                        do {
                            let data = try url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
                            result(["path": url.path,"bookmark": data.base64EncodedString()])
                        } catch {
                            result(FlutterError(code: "UnexpectedError", message: "Error while creating bookmark \(error) for \(url)", details: nil))
                        }
                        
                    }else{
                        result(["path": url.path])
                    }
                    
                } else {
                    result(FlutterError(code: "InvalidBookmark", message: "Bookmark is no file url. \(url)", details: nil))
                    return
                }
            } catch {
                result(FlutterError(code: "UnexpectedError", message: "Error while resolving bookmark \(error)", details: nil))
            }
        case "startAccessingSecurityScopedResource":
            guard let file = args["file"] as? String,
                  let url = resolvedUrls[file] else {
                result(FlutterError(code: "InvalidArguments", message: "expected file argument to be string.", details: nil))
                return
            }
            //      let url = URL(fileURLWithPath: file)
            result(url.startAccessingSecurityScopedResource())
        case "stopAccessingSecurityScopedResource":
            guard let file = args["file"] as? String,
                  let url = resolvedUrls[file] else {
                result(FlutterError(code: "InvalidArguments", message: "expected file argument to be string.", details: nil))
                return
            }
            //      let url = URL(fileURLWithPath: file)
            url.stopAccessingSecurityScopedResource()
            result(true)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
