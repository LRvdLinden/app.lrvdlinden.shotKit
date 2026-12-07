import AppKit
import CoreImage
import CoreImage.CIFilterBuiltins
import CoreText

/// Draws annotations into a Core Graphics context whose y axis points down (top-left origin).
/// Used both on screen (SwiftUI Canvas) and when exporting the final image.
enum AnnotationRenderer {
    static func draw(_ annotations: [Annotation], in ctx: CGContext, pixelated: CGImage?, imageSize: CGSize) {
        for a in annotations { draw(a, in: ctx, pixelated: pixelated, imageSize: imageSize) }
    }

    static func draw(_ a: Annotation, in ctx: CGContext, pixelated: CGImage?, imageSize: CGSize) {
        ctx.saveGState()
        defer { ctx.restoreGState() }
        let color = a.color.usingColorSpace(.sRGB) ?? a.color
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.setLineWidth(a.lineWidth)
        ctx.setStrokeColor(color.cgColor)
        ctx.setFillColor(color.cgColor)
        let shadow = { ctx.setShadow(offset: CGSize(width: 0, height: a.lineWidth * 0.4), blur: a.lineWidth * 1.5,
                                     color: NSColor.black.withAlphaComponent(0.35).cgColor) }

        switch a.kind {
        case .rectangle:
            shadow()
            ctx.stroke(a.rect)
        case .ellipse:
            shadow()
            ctx.strokeEllipse(in: a.rect)
        case .line:
            shadow()
            ctx.strokeLineSegments(between: [a.start, a.end])
        case .arrow:
            shadow()
            drawArrow(from: a.start, to: a.end, width: a.lineWidth, in: ctx)
        case .highlight:
            ctx.setBlendMode(.multiply)
            ctx.setFillColor(color.withAlphaComponent(0.45).cgColor)
            ctx.fill(a.rect)
        case .blur:
            guard let pixelated else { break }
            ctx.clip(to: a.rect)
            drawImage(pixelated, in: CGRect(origin: .zero, size: imageSize), ctx: ctx)
        case .counter:
            let r = a.counterRadius
            shadow()
            ctx.fillEllipse(in: CGRect(x: a.start.x - r, y: a.start.y - r, width: r * 2, height: r * 2))
            ctx.setShadow(offset: .zero, blur: 0, color: nil)
            drawCentered(String(a.number), center: a.start, size: r * 1.15, color: contrastColor(for: color), in: ctx)
        case .text:
            shadow()
            drawText(a, color: color, in: ctx)
        case .select, .crop:
            break
        }
    }

    // MARK: Pieces

    private static func drawArrow(from s: CGPoint, to e: CGPoint, width: CGFloat, in ctx: CGContext) {
        let angle = atan2(e.y - s.y, e.x - s.x)
        let length = hypot(e.x - s.x, e.y - s.y)
        let head = min(max(width * 4.5, 14), length * 0.6)
        let base = CGPoint(x: e.x - head * 0.8 * cos(angle), y: e.y - head * 0.8 * sin(angle))
        ctx.strokeLineSegments(between: [s, base])
        let spread: CGFloat = .pi / 7
        let p1 = CGPoint(x: e.x - head * cos(angle - spread), y: e.y - head * sin(angle - spread))
        let p2 = CGPoint(x: e.x - head * cos(angle + spread), y: e.y - head * sin(angle + spread))
        ctx.beginPath()
        ctx.move(to: e)
        ctx.addLine(to: p1)
        ctx.addLine(to: p2)
        ctx.closePath()
        ctx.fillPath()
    }

    /// Draws an image right side up in a y-down context.
    static func drawImage(_ image: CGImage, in rect: CGRect, ctx: CGContext) {
        ctx.saveGState()
        ctx.translateBy(x: rect.minX, y: rect.maxY)
        ctx.scaleBy(x: 1, y: -1)
        ctx.draw(image, in: CGRect(origin: .zero, size: rect.size))
        ctx.restoreGState()
    }

    private static func contrastColor(for c: NSColor) -> NSColor {
        let rgb = c.usingColorSpace(.sRGB) ?? c
        let lum = 0.299 * rgb.redComponent + 0.587 * rgb.greenComponent + 0.114 * rgb.blueComponent
        return lum > 0.65 ? .black : .white
    }

    private static func font(size: CGFloat, bold: Bool) -> CTFont {
        NSFont.systemFont(ofSize: size, weight: bold ? .bold : .semibold) as CTFont
    }

    private static func line(_ s: String, size: CGFloat, color: NSColor, bold: Bool = true) -> CTLine {
        let attr = NSAttributedString(string: s, attributes: [
            NSAttributedString.Key(kCTFontAttributeName as String): font(size: size, bold: bold),
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): color.cgColor,
        ])
        return CTLineCreateWithAttributedString(attr)
    }

    private static func drawCentered(_ s: String, center: CGPoint, size: CGFloat, color: NSColor, in ctx: CGContext) {
        let l = line(s, size: size, color: color)
        let b = CTLineGetBoundsWithOptions(l, .useOpticalBounds)
        ctx.saveGState()
        ctx.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
        ctx.textPosition = CGPoint(x: center.x - b.width / 2 - b.minX, y: center.y + b.height / 2 + b.minY)
        CTLineDraw(l, ctx)
        ctx.restoreGState()
    }

    static func textSize(_ a: Annotation) -> CGSize {
        let lines = (a.text.isEmpty ? " " : a.text).components(separatedBy: "\n")
        var width: CGFloat = 0
        for s in lines {
            let l = line(s, size: a.fontSize, color: .black)
            width = max(width, CGFloat(CTLineGetTypographicBounds(l, nil, nil, nil)))
        }
        return CGSize(width: width + a.fontSize * 0.8, height: CGFloat(lines.count) * a.fontSize * 1.25 + a.fontSize * 0.5)
    }

    private static func drawText(_ a: Annotation, color: NSColor, in ctx: CGContext) {
        guard !a.text.isEmpty else { return }
        let lines = a.text.components(separatedBy: "\n")
        let pad = a.fontSize * 0.4
        let lineHeight = a.fontSize * 1.25
        ctx.saveGState()
        ctx.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
        for (i, s) in lines.enumerated() {
            let l = line(s, size: a.fontSize, color: color)
            var ascent: CGFloat = 0
            CTLineGetTypographicBounds(l, &ascent, nil, nil)
            ctx.textPosition = CGPoint(x: a.start.x + pad, y: a.start.y + pad * 0.6 + ascent + CGFloat(i) * lineHeight)
            CTLineDraw(l, ctx)
        }
        ctx.restoreGState()
    }

    // MARK: Export

    /// The pixelated version of the whole image, used by the blur tool.
    static func pixelate(_ image: CGImage) -> CGImage? {
        let ci = CIImage(cgImage: image)
        let filter = CIFilter.pixellate()
        filter.inputImage = ci.clampedToExtent()
        filter.scale = Float(max(10, CGFloat(image.width) / 90))
        filter.center = .zero
        let context = CIContext()
        guard let out = filter.outputImage?.cropped(to: ci.extent) else { return nil }
        return context.createCGImage(out, from: ci.extent)
    }

    /// Flattens the image and its annotations into one image.
    static func render(image: CGImage, annotations: [Annotation], pixelated: CGImage?) -> CGImage? {
        let w = image.width, h = image.height
        guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        ctx.translateBy(x: 0, y: CGFloat(h))
        ctx.scaleBy(x: 1, y: -1)
        let size = CGSize(width: w, height: h)
        drawImage(image, in: CGRect(origin: .zero, size: size), ctx: ctx)
        draw(annotations, in: ctx, pixelated: pixelated, imageSize: size)
        return ctx.makeImage()
    }
}
