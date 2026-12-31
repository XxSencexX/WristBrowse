# WristBrowse

WristBrowse is a small, open source, text first web browser proof of concept for Apple Watch. It lets you enter an HTTP or HTTPS address and reads the page with `URLSession`, then presents the title and readable text in a watch sized interface.

## What it does

- Opens HTTP and HTTPS pages over the network.
- Extracts a page title and readable text, removing script, style, and SVG blocks.
- Keeps the response size bounded to 1 MB and uses a 20 second request timeout.
- Uses normal Xcode signing and deployment for a watchOS app.

This is not a full graphical browser: it does not render CSS, run JavaScript, follow links, or provide a jailbreak. Apple does not provide `WKWebView` on watchOS, so this project uses a lightweight text reader instead. Installing on a physical watch requires a compatible Xcode/macOS setup, a paired iPhone, and signing with your Apple developer team. No signing credentials are included here.

## Build

Requirements: macOS with Xcode 15 or newer, watchOS 10 SDK, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
xcodegen generate
open WristBrowse.xcodeproj
```

In Xcode, select your development team in **Signing & Capabilities**, choose a paired Apple Watch destination, and run the `WristBrowse` target. Bundle ID is `dev.wristbrowse.app`; change it in `project.yml` if it conflicts with an ID you use.

## Security and limitations

Only `http` and `https` URLs are accepted. App Transport Security remains enabled, and the app does not request a broad arbitrary-load exception. Sites that require JavaScript, authentication flows, or complex layouts may not be readable. Treat fetched page content as untrusted.

## Contributing

Issues and pull requests are welcome. Keep the app compatible with the public watchOS SDK and avoid bypassing Apple's signing or platform security.

## License

MIT. See [LICENSE](LICENSE).

