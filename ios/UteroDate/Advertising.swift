import GoogleMobileAds
import SwiftUI
import UIKit
import UserMessagingPlatform

/// Gestisce consenso (UMP) e avvio del SDK Google Mobile Ads.
///
/// Gli annunci sono sempre **non personalizzati** (`npa=1`) e l'app non chiede il
/// consenso al tracciamento (ATT): nessun accesso all'IDFA. I dati del ciclo non
/// vengono mai passati al SDK.
@MainActor
@Observable
final class AdsManager {
    static let shared = AdsManager()

    /// ID unità banner: in Debug quello di test di Google, in Release quello reale.
    #if DEBUG
    static let bannerUnitID = "ca-app-pub-3940256099942544/2435281174"
    #else
    static let bannerUnitID = "ca-app-pub-7196526664587641/8419831200"
    #endif

    /// `--no-ads` disattiva gli annunci (usato per gli screenshot dell'App Store).
    static let isDisabled = ProcessInfo.processInfo.arguments.contains("--no-ads")

    private(set) var canRequestAds = false
    private(set) var isPrivacyOptionsRequired = false
    private var hasStarted = false
    private var isSDKStarted = false

    private init() {}

    /// Aggiorna lo stato del consenso, mostra il modulo se necessario e avvia il SDK.
    func start() {
        guard !Self.isDisabled, !hasStarted else { return }
        hasStarted = true

        let parameters = RequestParameters()
        ConsentInformation.shared.requestConsentInfoUpdate(with: parameters) { [weak self] error in
            Task { @MainActor in
                guard let self else { return }
                if error == nil {
                    try? await ConsentForm.loadAndPresentIfRequired(from: Self.topViewController())
                }
                self.refreshConsentState()
            }
        }
        // Consenso già raccolto in una sessione precedente: si può partire subito.
        refreshConsentState()
    }

    /// Riapre il modulo per modificare le preferenze sulla privacy.
    func presentPrivacyOptions() {
        Task {
            try? await ConsentForm.presentPrivacyOptionsForm(from: Self.topViewController())
            refreshConsentState()
        }
    }

    private func refreshConsentState() {
        let info = ConsentInformation.shared
        canRequestAds = info.canRequestAds
        isPrivacyOptionsRequired = info.privacyOptionsRequirementStatus == .required
        if canRequestAds, !isSDKStarted {
            isSDKStarted = true
            MobileAds.shared.start()
        }
    }

    /// Il controller in primo piano (es. il foglio Informazioni), da cui presentare i moduli UMP.
    private static func topViewController() -> UIViewController? {
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        var top = window?.rootViewController
        while let presented = top?.presentedViewController { top = presented }
        return top
    }

    static func makeRequest() -> Request {
        let request = Request()
        let extras = Extras()
        extras.additionalParameters = ["npa": "1"]
        request.register(extras)
        return request
    }
}

/// Banner adattivo ancorato, da mostrare in fondo allo schermo.
struct AdBanner: View {
    @State private var ads = AdsManager.shared
    @State private var isLoaded = false

    var body: some View {
        if ads.canRequestAds && !AdsManager.isDisabled {
            GeometryReader { proxy in
                let size = largeAnchoredAdaptiveBanner(width: proxy.size.width)
                BannerContainer(adSize: size, isLoaded: $isLoaded)
                    .frame(width: size.size.width, height: size.size.height)
                    .frame(maxWidth: .infinity)
            }
            .frame(height: isLoaded ? bannerHeight : 0)
            .clipped()
            .accessibilityLabel(Text("Pubblicità"))
        }
    }

    private var bannerHeight: CGFloat {
        let width = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.screen.bounds.width }
            .first ?? 390
        return largeAnchoredAdaptiveBanner(width: width).size.height
    }
}

private struct BannerContainer: UIViewRepresentable {
    let adSize: AdSize
    @Binding var isLoaded: Bool

    func makeCoordinator() -> Coordinator { Coordinator(isLoaded: $isLoaded) }

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: adSize)
        banner.adUnitID = AdsManager.bannerUnitID
        banner.delegate = context.coordinator
        banner.load(AdsManager.makeRequest())
        return banner
    }

    func updateUIView(_ banner: BannerView, context: Context) {
        guard !isAdSizeEqualToSize(size1: banner.adSize, size2: adSize) else { return }
        banner.adSize = adSize
        banner.load(AdsManager.makeRequest())
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        @Binding var isLoaded: Bool

        init(isLoaded: Binding<Bool>) { _isLoaded = isLoaded }

        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            isLoaded = true
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            isLoaded = false
        }
    }
}
