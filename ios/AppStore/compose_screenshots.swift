#!/usr/bin/env swift
// Compone gli screenshot per l'App Store: sfondo sfumato, titolo e screenshot
// con angoli arrotondati. Mantiene le dimensioni esatte richieste da Apple.
// Uso: swift compose_screenshots.swift   (dopo make_screenshots.sh)
import AppKit

let here = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
let rawDir = here.appendingPathComponent("screenshots/raw")
let outDir = here.appendingPathComponent("screenshots/final")
try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

// Didascalie per lingua da metadata-translations.json ("it", "en-US", ...).
let langKeys = ["it": "it", "en": "en-US", "es": "es-ES", "fr": "fr-FR", "de": "de-DE"]
let translations = try JSONSerialization.jsonObject(
    with: Data(contentsOf: here.appendingPathComponent("metadata-translations.json"))) as! [String: Any]
func captions(for lang: String) -> [String: (title: String, subtitle: String)] {
    let entry = translations[langKeys[lang] ?? lang] as! [String: Any]
    let caps = entry["captions"] as! [String: [String: String]]
    return caps.mapValues { ($0["title"]!, $0["subtitle"]!) }
}

func color(_ hex: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
}

func compose(raw: URL, caption: (title: String, subtitle: String), dark: Bool, out: URL) throws {
    guard let shot = NSImage(contentsOf: raw),
          let rep = shot.representations.first else { throw CocoaError(.fileReadCorruptFile) }
    let W = CGFloat(rep.pixelsWide), H = CGFloat(rep.pixelsHigh)
    let isPad = W / H > 0.6

    guard let ctx = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpace(name: CGColorSpace.sRGB)!,
                              bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
    else { throw CocoaError(.fileWriteUnknown) }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)

    // Sfondo
    let colors = dark ? [color(0x1B1440), color(0x4B1E78), color(0x1E2A78)]
                      : [color(0x6A7FEA), color(0xB07BE0), color(0xF29BC4)]
    NSGradient(colors: colors)!.draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -60)

    // Testi (coordinate con origine in basso a sinistra)
    let titleSize = W * (isPad ? 0.062 : 0.083)
    let subSize = W * (isPad ? 0.026 : 0.040)
    let para = NSMutableParagraphStyle(); para.alignment = .center; para.lineHeightMultiple = 0.95
    let title = NSAttributedString(string: caption.title, attributes: [
        .font: NSFont.systemFont(ofSize: titleSize, weight: .heavy),
        .foregroundColor: NSColor.white, .paragraphStyle: para,
    ])
    let sub = NSAttributedString(string: caption.subtitle, attributes: [
        .font: NSFont.systemFont(ofSize: subSize, weight: .medium),
        .foregroundColor: NSColor.white.withAlphaComponent(0.85), .paragraphStyle: para,
    ])
    let top = H * 0.045
    let textWidth = W * 0.88
    let titleH = title.boundingRect(with: NSSize(width: textWidth, height: H), options: .usesLineFragmentOrigin).height
    let subH = sub.boundingRect(with: NSSize(width: textWidth, height: H), options: .usesLineFragmentOrigin).height
    title.draw(with: NSRect(x: (W - textWidth) / 2, y: H - top - titleH, width: textWidth, height: titleH),
               options: .usesLineFragmentOrigin)
    sub.draw(with: NSRect(x: (W - textWidth) / 2, y: H - top - titleH - subH * 1.4, width: textWidth, height: subH),
             options: .usesLineFragmentOrigin)

    // Screenshot ridotto, con bordo e ombra
    let textBottom = top + titleH + subH * 1.4 + H * 0.035
    let scale = (H - textBottom) / H * (isPad ? 1.0 : 1.0)
    let sw = W * scale * (isPad ? 0.92 : 0.9), sh = H * scale * (isPad ? 0.92 : 0.9)
    let rect = NSRect(x: (W - sw) / 2, y: H - textBottom - sh, width: sw, height: sh)
    let radius = sw * (isPad ? 0.035 : 0.10)
    let frame = NSBezierPath(roundedRect: rect.insetBy(dx: -W * 0.012, dy: -W * 0.012),
                             xRadius: radius + W * 0.012, yRadius: radius + W * 0.012)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.35)
    shadow.shadowBlurRadius = W * 0.03
    shadow.shadowOffset = NSSize(width: 0, height: -W * 0.01)
    shadow.set()
    color(0x111111).setFill()
    frame.fill()
    NSGraphicsContext.restoreGraphicsState()

    NSGraphicsContext.saveGraphicsState()
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).addClip()
    shot.draw(in: rect, from: .zero, operation: .copy, fraction: 1)
    NSGraphicsContext.restoreGraphicsState()

    NSGraphicsContext.restoreGraphicsState()
    let png = NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!
    try png.write(to: out)
}

let langs = (try FileManager.default.contentsOfDirectory(atPath: rawDir.path))
    .filter { langKeys[$0] != nil }.sorted()
for lang in langs {
    let caps = captions(for: lang)
    let inDir = rawDir.appendingPathComponent(lang), langOut = outDir.appendingPathComponent(lang)
    try? FileManager.default.createDirectory(at: langOut, withIntermediateDirectories: true)
    let files = (try FileManager.default.contentsOfDirectory(atPath: inDir.path)).filter { $0.hasSuffix(".png") }.sorted()
    for file in files {
        let base = (file as NSString).deletingPathExtension
        guard let dash = base.firstIndex(of: "-") else { continue }
        let key = String(base[base.index(after: dash)...])
        guard let caption = caps[key] else { continue }
        try compose(raw: inDir.appendingPathComponent(file), caption: caption, dark: key.contains("dark"),
                    out: langOut.appendingPathComponent(file))
        print("✓ \(lang)/\(file)")
    }
}
print("Screenshot finali in \(outDir.path)/<lingua>")
