// Draws app/icon.svg at every icon size: mkdir Clot.iconset; swift scripts/icon.swift app/icon.svg Clot.iconset; iconutil -c icns -o app/Clot.icns Clot.iconset
import AppKit
let a = CommandLine.arguments, svg = NSImage(contentsOfFile: a[1])!
for (n, px) in [("16x16",16),("16x16@2x",32),("32x32",32),("32x32@2x",64),("128x128",128),("128x128@2x",256),("256x256",256),("256x256@2x",512),("512x512",512),("512x512@2x",1024)] {
  let r = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: r)
  NSGraphicsContext.current!.imageInterpolation = .high
  svg.draw(in: NSRect(x: 0, y: 0, width: px, height: px))
  try! r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(a[2])/icon_\(n).png"))
}
