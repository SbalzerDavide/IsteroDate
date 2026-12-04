// Banner pubblicitario Google AdSense (solo versione web/PWA).
// Gli annunci sono NON personalizzati. Il consenso GDPR (UE/SEE/UK) è gestito
// dal CMP di Google, da attivare in AdSense > Privacy e messaggi.
(function () {
    var ADSENSE_CLIENT = 'ca-pub-7196526664587641';
    // ID dell'unità annuncio "display" creata in AdSense > Annunci > Per unità annuncio.
    // Finché è vuoto il banner non viene caricato.
    var ADSENSE_SLOT = '9730089621'; // uterodate_web_bottom_banner

    var container = document.getElementById('ad-banner');
    if (!container || !ADSENSE_SLOT) return;

    var ins = document.createElement('ins');
    ins.className = 'adsbygoogle';
    ins.style.display = 'block';
    ins.setAttribute('data-ad-client', ADSENSE_CLIENT);
    ins.setAttribute('data-ad-slot', ADSENSE_SLOT);
    ins.setAttribute('data-ad-format', 'auto');
    ins.setAttribute('data-full-width-responsive', 'true');
    container.appendChild(ins);

    window.adsbygoogle = window.adsbygoogle || [];
    // Richiede solo annunci non personalizzati (nessuna profilazione).
    window.adsbygoogle.requestNonPersonalizedAds = 1;
    window.adsbygoogle.push({});

    var s = document.createElement('script');
    s.async = true;
    s.crossOrigin = 'anonymous';
    s.src = 'https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=' + ADSENSE_CLIENT;
    document.head.appendChild(s);

    container.hidden = false;
})();
