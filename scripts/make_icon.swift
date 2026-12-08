// Draws the RedditMac app icon and writes Resources/AppIcon.icns
// and Resources/AppIcon-1024.png. Needs only macOS (no Xcode):
//
//   swift scripts/make_icon.swift
//
// Design: an orange squircle on Apple's macOS icon grid (824pt body on a
// 1024pt canvas) with a white speech bubble holding an upvote arrow.
// Coordinates below are in a 1024×1024 space with y pointing down.

import AppKit
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let resources = root.appendingPathComponent("Resources")
let iconset = FileManager.default.temporaryDirectory.appendingPathComponent("AppIcon.iconset")

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha
    )
}

/// A superellipse, close to Apple's continuous-corner icon shape.
func squircle(x: CGFloat, y: CGFloat, size: CGFloat, n: CGFloat = 5) -> CGPath {
    let path = CGMutablePath()
    let r = size / 2, cx = x + r, cy = y + r
    let steps = 720
    for i in 0..<steps {
        let t = 2 * CGFloat.pi * CGFloat(i) / CGFloat(steps)
        let c = cos(t), s = sin(t)
        let px = cx + r * copysign(pow(abs(c), 2 / n), c)
        let py = cy + r * copysign(pow(abs(s), 2 / n), s)
        if i == 0 { path.move(to: CGPoint(x: px, y: py)) } else { path.addLine(to: CGPoint(x: px, y: py)) }
    }
    path.closeSubpath()
    return path
}

func bubble() -> CGPath {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 512, y: 240))
    p.addCurve(to: CGPoint(x: 800, y: 490), control1: CGPoint(x: 696, y: 240), control2: CGPoint(x: 800, y: 352))
    p.addCurve(to: CGPoint(x: 512, y: 740), control1: CGPoint(x: 800, y: 628), control2: CGPoint(x: 696, y: 740))
    p.addCurve(to: CGPoint(x: 398, y: 724), control1: CGPoint(x: 470, y: 740), control2: CGPoint(x: 432, y: 734))
    p.addLine(to: CGPoint(x: 300, y: 790))
    p.addCurve(to: CGPoint(x: 278, y: 774), control1: CGPoint(x: 288, y: 798), control2: CGPoint(x: 274, y: 788))
    p.addLine(to: CGPoint(x: 302, y: 690))
    p.addCurve(to: CGPoint(x: 224, y: 490), control1: CGPoint(x: 252, y: 650), control2: CGPoint(x: 224, y: 574))
    p.addCurve(to: CGPoint(x: 512, y: 240), control1: CGPoint(x: 224, y: 352), control2: CGPoint(x: 328, y: 240))
    p.closeSubpath()
    return p
}

func arrow() -> CGPath {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 512, y: 330))
    p.addCurve(to: CGPoint(x: 537, y: 342), control1: CGPoint(x: 522, y: 330), control2: CGPoint(x: 530, y: 334))
    p.addLine(to: CGPoint(x: 652, y: 470))
    p.addCurve(to: CGPoint(x: 634, y: 510), control1: CGPoint(x: 666, y: 486), control2: CGPoint(x: 655, y: 510))
    p.addLine(to: CGPoint(x: 576, y: 510))
    p.addLine(to: CGPoint(x: 576, y: 618))
    p.addCurve(to: CGPoint(x: 548, y: 646), control1: CGPoint(x: 576, y: 634), control2: CGPoint(x: 563, y: 646))
    p.addLine(to: CGPoint(x: 476, y: 646))
    p.addCurve(to: CGPoint(x: 448, y: 618), control1: CGPoint(x: 461, y: 646), control2: CGPoint(x: 448, y: 634))
    p.addLine(to: CGPoint(x: 448, y: 510))
    p.addLine(to: CGPoint(x: 390, y: 510))
    p.addCurve(to: CGPoint(x: 372, y: 470), control1: CGPoint(x: 369, y: 510), control2: CGPoint(x: 358, y: 486))
    p.addLine(to: CGPoint(x: 487, y: 342))
    p.addCurve(to: CGPoint(x: 512, y: 330), control1: CGPoint(x: 494, y: 334), control2: CGPoint(x: 502, y: 330))
    p.closeSubpath()
    return p
}

func linear(_ top: UInt32, _ bottom: UInt32) -> CGGradient {
    CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [rgb(top), rgb(bottom)] as CFArray, locations: [0, 1])!
}

/// Fills `path` with a vertical gradient, optionally with a drop shadow.
func fill(_ ctx: CGContext, _ path: CGPath, _ gradient: CGGradient, from y0: CGFloat, to y1: CGFloat,
          shadow: (dy: CGFloat, blur: CGFloat, alpha: CGFloat)? = nil, scale: CGFloat) {
    ctx.saveGState()
    if let shadow {
        // Shadow offsets are in device space, where y points up.
        ctx.setShadow(offset: CGSize(width: 0, height: -shadow.dy * scale), blur: shadow.blur * scale,
                      color: CGColor(gray: 0, alpha: shadow.alpha))
    }
    ctx.beginTransparencyLayer(auxiliaryInfo: nil)
    ctx.addPath(path)
    ctx.clip()
    ctx.drawLinearGradient(gradient, start: CGPoint(x: 512, y: y0), end: CGPoint(x: 512, y: y1), options: [])
    ctx.endTransparencyLayer()
    ctx.restoreGState()
}

func render(pixels: Int) -> Data {
    let ctx = CGContext(
        data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    let scale = CGFloat(pixels) / 1024
    ctx.translateBy(x: 0, y: CGFloat(pixels))
    ctx.scaleBy(x: scale, y: -scale)

    let body = squircle(x: 100, y: 100, size: 824)
    fill(ctx, body, linear(0xFF8C4E, 0xEC3B10), from: 100, to: 924, shadow: (12, 36, 0.35), scale: scale)

    // Soft sheen from the top edge.
    ctx.saveGState()
    ctx.addPath(body)
    ctx.clip()
    let sheen = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                           colors: [rgb(0xFFFFFF, 0.22), rgb(0xFFFFFF, 0)] as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(sheen, startCenter: CGPoint(x: 512, y: 100), startRadius: 0,
                           endCenter: CGPoint(x: 512, y: 100), endRadius: 740, options: [])
    ctx.restoreGState()

    fill(ctx, bubble(), linear(0xFFFFFF, 0xFFE9DE), from: 240, to: 798, shadow: (10, 32, 0.25), scale: scale)
    fill(ctx, arrow(), linear(0xFF7B39, 0xE4350B), from: 330, to: 646, scale: scale)

    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    return rep.representation(using: .png, properties: [:])!
}

let fm = FileManager.default
try? fm.removeItem(at: iconset)
try fm.createDirectory(at: iconset, withIntermediateDirectories: true)
try fm.createDirectory(at: resources, withIntermediateDirectories: true)

for points in [16, 32, 128, 256, 512] {
    try render(pixels: points).write(to: iconset.appendingPathComponent("icon_\(points)x\(points).png"))
    try render(pixels: points * 2).write(to: iconset.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
}
try render(pixels: 1024).write(to: resources.appendingPathComponent("AppIcon-1024.png"))

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", resources.appendingPathComponent("AppIcon.icns").path]
try iconutil.run()
iconutil.waitUntilExit()
guard iconutil.terminationStatus == 0 else {
    FileHandle.standardError.write("iconutil failed\n".data(using: .utf8)!)
    exit(1)
}
print("Wrote Resources/AppIcon.icns and Resources/AppIcon-1024.png")
