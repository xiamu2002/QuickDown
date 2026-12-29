// 生成速下图标：扩展 PNG + AppIcon.icns
// 用法: swift Scripts/make_icons.swift <输出目录>
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

func makeContext(_ size: Int) -> CGContext {
    return CGContext(
        data: nil, width: size, height: size,
        bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
}

func writePNG(_ img: CGImage, to url: URL) {
    let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, img, nil)
    CGImageDestinationFinalize(dest)
}

/// 绘制速下 App 图标 v3（1024 画布等比缩放）：
/// 严格遵循 macOS 官方图标网格：圆角矩形占画布 804/1000（四周留 ~10% 边距），
/// 圆角半径 181/1000 —— 与系统其他图标视觉尺寸一致、不显突兀。
/// 翠绿→深青绿三段渐变 + 字形柔光晕 + 顶部玻璃高光 + 底部暗角；
/// 白色字形 = 双层下冲箭头（快进朝下）+ 接纳托盘，带柔和投影。
func drawDownloadIcon(size: Int) -> CGImage {
    let ctx = makeContext(size)
    let s = CGFloat(size)
    ctx.clear(CGRect(x: 0, y: 0, width: s, height: s))

    // ---- 圆角背景（Apple 网格：824/1024 内容区，185.4/1024 圆角）----
    let inset = s * 0.098
    let rect = CGRect(x: inset, y: inset, width: s - inset * 2, height: s - inset * 2)
    let path = CGPath(roundedRect: rect, cornerWidth: s * 0.181, cornerHeight: s * 0.181, transform: nil)
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()

    // 背景渐变：亮翠绿 -> 品牌绿 -> 深青绿（对角三段，与扩展品牌色统一）
    let bgColors = [
        CGColor(srgbRed: 0.24, green: 0.85, blue: 0.55, alpha: 1),
        CGColor(srgbRed: 0.10, green: 0.63, blue: 0.34, alpha: 1),
        CGColor(srgbRed: 0.02, green: 0.35, blue: 0.27, alpha: 1),
    ] as CFArray
    let bg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bgColors, locations: [0, 0.52, 1])!
    ctx.drawLinearGradient(bg,
                           start: CGPoint(x: rect.minX, y: rect.maxY),
                           end: CGPoint(x: rect.maxX, y: rect.minY),
                           options: [])

    // 字形背后柔光晕（提亮中心，让白色字形更通透）
    let glow = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [
        CGColor(srgbRed: 0.80, green: 1.00, blue: 0.88, alpha: 0.24),
        CGColor(srgbRed: 0.80, green: 1.00, blue: 0.88, alpha: 0),
    ] as CFArray, locations: [0, 1])!
    let glowCenter = CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.56)
    ctx.drawRadialGradient(glow,
                           startCenter: glowCenter, startRadius: 0,
                           endCenter: glowCenter, endRadius: rect.width * 0.52,
                           options: [])

    // 顶部玻璃高光（左上径向白光）
    let hl = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [
        CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.26),
        CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0),
    ] as CFArray, locations: [0, 1])!
    let hlCenter = CGPoint(x: rect.minX + rect.width * 0.28, y: rect.maxY - rect.height * 0.20)
    ctx.drawRadialGradient(hl,
                           startCenter: hlCenter, startRadius: 0,
                           endCenter: hlCenter, endRadius: rect.width * 0.85,
                           options: [])

    // 底部暗角（收拢视觉重心，增加立体感）
    let dk = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [
        CGColor(srgbRed: 0.01, green: 0.10, blue: 0.06, alpha: 0.28),
        CGColor(srgbRed: 0.01, green: 0.10, blue: 0.06, alpha: 0),
    ] as CFArray, locations: [0, 1])!
    let dkCenter = CGPoint(x: rect.midX, y: rect.minY)
    ctx.drawRadialGradient(dk,
                           startCenter: dkCenter, startRadius: 0,
                           endCenter: dkCenter, endRadius: rect.height * 0.70,
                           options: [])

    // 内侧玻璃描边（1px 级别的细亮边，大图下呈现质感）
    ctx.setStrokeColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.14))
    ctx.setLineWidth(max(1, s * 0.005))
    ctx.addPath(path)
    ctx.strokePath()

    // ---- 白色「疾速下载」字形：双层下冲箭头（快进朝下）+ 托盘 ----
    // 坐标系原点在左下、y 向上；字形在内容区内垂直居中、上下留边均衡
    let cx = s * 0.5
    let half = s * 0.235       // 箭头半宽

    ctx.setStrokeColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.setLineWidth(s * 0.105)
    // 字形柔和投影（视觉上落在背景上）
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.018), blur: s * 0.035,
                  color: CGColor(srgbRed: 0.00, green: 0.14, blue: 0.07, alpha: 0.38))

    // 上层箭头
    let upper = CGMutablePath()
    upper.move(to: CGPoint(x: cx - half, y: s * 0.795))
    upper.addLine(to: CGPoint(x: cx, y: s * 0.60))
    upper.addLine(to: CGPoint(x: cx + half, y: s * 0.795))
    ctx.addPath(upper)
    ctx.strokePath()

    // 下层箭头
    let lower = CGMutablePath()
    lower.move(to: CGPoint(x: cx - half, y: s * 0.58))
    lower.addLine(to: CGPoint(x: cx, y: s * 0.385))
    lower.addLine(to: CGPoint(x: cx + half, y: s * 0.58))
    ctx.addPath(lower)
    ctx.strokePath()

    // 托盘：短圆头粗线，与箭头同宽视觉，稳定收底
    let trayY = s * 0.20
    let trayHalf = s * 0.205
    let tray = CGMutablePath()
    tray.move(to: CGPoint(x: cx - trayHalf, y: trayY))
    tray.addLine(to: CGPoint(x: cx + trayHalf, y: trayY))
    ctx.addPath(tray)
    ctx.strokePath()

    ctx.restoreGState()

    return ctx.makeImage()!
}

// MARK: - 源图标（Resources/AppIconSource.png 存在时优先使用）

/// 从源图高质量缩放出指定尺寸
func scaledImage(from source: CGImage, size: Int) -> CGImage {
    let ctx = makeContext(size)
    ctx.interpolationQuality = .high
    ctx.draw(source, in: CGRect(x: 0, y: 0, width: CGFloat(size), height: CGFloat(size)))
    return ctx.makeImage()!
}

/// 读取源图标；不存在返回 nil（此时回退到程序绘制的图标）
func loadSourceIcon(_ url: URL) -> CGImage? {
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else { return nil }
    return img
}

// MARK: - main

let args = CommandLine.arguments
guard args.count >= 2 else {
    print("用法: swift make_icons.swift <项目根目录>")
    exit(1)
}
let root = URL(fileURLWithPath: args[1], isDirectory: true)
let resDir = root.appendingPathComponent("Resources")
try? FileManager.default.createDirectory(at: resDir, withIntermediateDirectories: true)

// 源图标：Resources/AppIconSource.png（1024×1024，正式图标素材）
let sourceImage = loadSourceIcon(resDir.appendingPathComponent("AppIconSource.png"))
func renderIcon(size: Int) -> CGImage {
    if let source = sourceImage { return scaledImage(from: source, size: size) }
    return drawDownloadIcon(size: size)   // 回退：程序绘制
}
if sourceImage != nil {
    print("使用源图标 AppIconSource.png")
} else {
    print("未找到 AppIconSource.png，使用程序绘制图标")
}

// 扩展图标使用与当前 macOS App 一致的 QuickDown.icns 导出图（128px PNG）。
// 嵌入素材可确保每次 CI 构建都不会被旧版程序绘制图标覆盖。
let extensionIconSource: CGImage? = {
    guard let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAYFBMVEUAAABfX18qKiqdm5rZ1tGljGuQdVbay7NnZ2fHtpthTDZYWFhjY2Opqan7+/s+PkB+foCWlpdMOyu+vsAwMTEuLi2cnJuAfoI/QEKEYT1+gIHApHvW1tdAP0VVVaqqqlUUiweZAAAAIHRSTlMA/v7+/v7+/wb//5RqBgj+/p7//pVbaf//////aP8DA7l7zTcAAApTSURBVHja7Ztrl+MoDoYjZOPEScWOXdfu2Z3//y8XiZvAgJ3q/rSnOD096VTF74MQQoByOv20n/bTftpP22n38/l8Oh9t4oP2jfsfiadP/PZT7vdvdt1D3Grt/b349ptp9pW3wDcMwfIv7w8EajMmjd/DTQPf+LX/5/WdLPAswotBeKfHKKUcwhyeT2/y21HSv8agn7THnR95vPvmzwOx3M/Y1/gP85d/TWQqtATh/oQ+9x67rlvNU9du08y79m+r6v4vFfOG/xwmuHP3WSFrq1OM2pHA+8pcdQxjhJeD+kX1LlXvpcvV3FJAGOPgIYJzTX8teTuNk3eDVgsE90P9B9PJSv/zke3shMPdZgiACM6784/GP9dfK/LmFxXs9z8SPPYG4eX0bh6X6buZkOsTKHcLoTgIeQDjQfinTUADACrTx7XQfXIT6r/ykSdMQf7dWXpoJDD/bLuBGQBQ2bxfnQvFSR6mQ0blf2HGzFByujYHgWaAgnQOuMGzDCCftRmTagxCGTNbJjgbD1CZvovwbFYicG/Z2b/1S4Kd1FRhsCZoTATyAAmAv8igHce3vD9zadWx4zDReE1TicA8rG6C8+kFJsC0+9TleTv/ZAQstHwtkgDvVS/IR8CuR/ghV2JAEfjCGrA1gl8Op0AcAOpjcD5dIbjgujp9vyw3ws2voiNIK8RPd00nALcGrzT5XZy3/cfMmJpe6oLl44T0Jkhnbwf4UnGCewAw6kH/w1uwk244DBff8OKQlpiHTIIgix8NAJN9s8+vnR+u1P5R/zL0smlqo+5HJduWwEYvAjhXAG7sAquINAhz7mlmRg794Px0CK0fR0lgbPBphyQ1gbEj3irTwANI/XlOU09+StRPQtaotUrSQRUnhJhB6igAO8BWnwG28sYpdN8nCWlIneNcoKagBvAiAMgAH0V980YFoC8A2NVaiTXU/H0QgALQXIg0CJe+oM8AS8kCkQAPAzhzlfSLAEMVoOPZFHcstNpe2z4QYiyFgEKkNQC6BIAGYMwAJl7AuxhCOor1j2ocuJkfk4JLND+Kob4AMNQAOCLx5Pep0w4AAkUhC1AxQAFgiAAqd0ITivl3QrrUyEzNWsQDtrroP5cBfuUAgwTYNrvL8J8emwCvNsdx8a+svwEY9gAApBfsAtgFQKkqwJwAeHlaHnQFQFkA9AvltQVg12IHAIcBzKpIAFAAMJrsA7PfIzam4Sv4rWdd37QIMET9S90CKPP3vwog9WsAQCPAWzi3pLeHAMNmoAGAOl2KL02AEbp0S30QoJruWoAhk0esWkB4oI2wDYDOESCUp4Bb3/Sm+1gD6PMdlHl9bceBBoBfYPWQDj8D6BIARn2XEqhjAMUo6G3aR4AgXwboOa+x2j4/b84CdzTGTjCXNzsJQNSnAdgAgNNXPjsjH1DzMQCRxyT6AkB03wEsmf7SDSEji1uUAwCbbd8kH9sDA1wEQF8AsBEAnedgyIra09AB+OPeKeu+BxD7EqdfAhiDvgKQAOfqctzbsxf6NRu8/pN2PwfAoF8AUBD0ldzZXRv5AHqAFcK5zyayRAChTwA6A3Cn3dYAzghHATp3qqRUAwBbAMD5ndinHQcIZ9+WIGnLBiDsEPsxBxAnFcoB0OOv1bTcA8RjiGSnL6bhkPffAowpQDIeDMDP3QOw/u/2xS6KhTaatwgAM/kSwJgC2HNCXoz+Wx8CBQkAZPHIxdzhstE3AF868fckPyJxPv8xwbHlA5ADmIgcbOeayf66Sy5vnRDIRD7/3QLQH4VNH/AA6aEAsYvQY3bnBX3TllG8AX0nBsHv9RSH4nMbADIA0+dRiUebbKAkr/U4fn192Zdf46ix1yA3qeDs0ADgbBjlNRjngH0/KJBbgUze6ev+IhIlvegetTsj8R3iXULDB0BcxmHIwXqTAcGC8dkVfUOQtC8A7aajedwvn5YeBFDx4E3DwJE+TH0sy2fNfMIug/aUW5kZtjqAf48BuFiy0AmY/m26V5Kv6lOjpKyzZ9y4+gW5tRpmACGzNgRGqN+qt+S/+pG2ohjuN9Ah7AFADrAAmWDMRnhHnoAXscWkPEPBMwBiHRo10EmkPqxPLgP9AkrFexRE9RSANAETQAZQkfY/M/oKkpNSte8DtxwgeYKcZi11/vGYnJa4J03g9oa7AOjHAMQqGL1gR36jHxKD6RmA1ASLPtnJUB35VF98lEKA68thgI0T0IkfLGPD6ZPEIEmlfFg7APCWX3tIAIRxgSP6pv/JqfXEcxBibtgAQFTlqx8OqeNYs0EyPTJ9QjcA6hiAHIJPSJJKM42JAPb0gc6s83OyDsVoHAWYEoCJHlEhCOK/qf+5flxVFDzlhNMEMbF3s8rMhC1Bav/SpYGfz88BwPTpFlORZhsCgHr/dfnOIJkQWM+IbqDSMeBc2juB68TGEZMZUNAXAc0GmQbAnNbhTMrfuKg4J0zmV49AJX01pbdnxy3g/BAyU3Ly+9ukx79tWEz0VeWwVOzQWwD5sQhvy+IO172gdNOezGkOfF4fcCnq+7RsckH+1rJA4RZYpfUT1getolwijf5Y1qfrW37A3AbgK5vi4aQncDmh1nyMMlx6Tny00+/HWv/hM/SAXKoF0G1sMEGYC59EsPLdqj+aoMwDdLv/II4pHED90qrriqMQt6phGEyuDLwZsgTJApztitHt8P1mt26Bs122tsfDbtcunNoEZcoSaRNKjlDTTw6K9gDudHuu5i69KpnCvTuKXlFIpGSZm/mFqr69fBL6pp3rdTQgN4fiyruzt48pwWIJ+otZAHFcavqzs8DkfRDO9SqeKxcNYayP8VUPnFTnpy4mKFOufqGhwIo+zz1xe00+UTXAnY5IeCf1EWpJfPELbIoSHMFoA3D0kGgkHkBMtgbkAo8GwM3mLnawZle8CBIhibVG3iyOfS+u6VVeTxoPaf1cem+VUolpoOJFsvOMbW0GB0LtjuAQtvKg0vIX+u/crmVzJsAkL3DDmCzrLl0fRwi3jCqvYOIgkBQPdM1qtrs1AdtsBlG/NMnVELaRgvR14aaLinEmWX1pDHBrl3VeoRQNP0uD614tfAYw+f2nS/6VvQEUT+LJvFPLZmMR4IbA5BTThqEY9f15lA+dUp/vZXcMwDtkhd1mReISvZKXp4OEYljSYjZ7BN49dqtaqaaS9mFJoTrYqsZpqhM4k/g7kvyAtbPRFA+UNZ/Tq+u0NDgrkiulDsktXei+7X/3tm8ArqNQsTxUtNmbeq+EMznmnLlGFfic8XY68I0JSRCKuTssVxaXK0i7+H0AVwv+hD5v0R5hksn6xsQUzfJVWCEpgGV5fDv8pRDjiShWkHW/xDtWN/BxLOLJ38/Qm/zBx+l0foLg9kgdadvzBoZ0AmfCx+3pb5ncrr58PEnLZXktFO+4tV+7eWPFRvuGPFnrzTCgNIQbjfBVjqzMUBSRh0gxk/rb6fuNvrDz+vp65fYI7Xq1b72Gn9mfi/foP/rKT+jPt79p9Be+6fRHn/6zz/6lPvy0n/bTftr/c/sfCoeUYd4CZAwAAAAASUVORK5CYII="),
          let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
    return CGImageSourceCreateImageAtIndex(source, 0, nil)
}()

// 扩展图标 -> <root>/Extension/icons/（扩展加载目录）
let extIcons = root.appendingPathComponent("Extension").appendingPathComponent("icons")
try? FileManager.default.createDirectory(at: extIcons, withIntermediateDirectories: true)
for size in [16, 48, 128] {
    let img = extensionIconSource.map { scaledImage(from: $0, size: size) } ?? renderIcon(size: size)
    writePNG(img, to: extIcons.appendingPathComponent("icon\(size).png"))
    print("扩展图标 icon\(size).png ✓")
}

let iconset = resDir.appendingPathComponent("AppIcon.iconset")
try? FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
let sizes: [(Int, String)] = [
    (16, "icon_16x16.png"),
    (32, "icon_16x16@2x.png"),
    (32, "icon_32x32.png"),
    (64, "icon_32x32@2x.png"),
    (128, "icon_128x128.png"),
    (256, "icon_128x128@2x.png"),
    (256, "icon_256x256.png"),
    (512, "icon_256x256@2x.png"),
    (512, "icon_512x512.png"),
    (1024, "icon_512x512@2x.png"),
]
for (size, name) in sizes {
    let img = renderIcon(size: size)
    writePNG(img, to: iconset.appendingPathComponent(name))
}
print("AppIcon.iconset ✓")

// iconutil -> icns
let icns = resDir.appendingPathComponent("AppIcon.icns")
let p = Process()
p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
p.arguments = ["-c", "icns", iconset.path, "-o", icns.path]
try? p.run()
p.waitUntilExit()
if FileManager.default.fileExists(atPath: icns.path) {
    print("AppIcon.icns ✓")
} else {
    print("iconutil 失败，请手动执行: iconutil -c icns \(iconset.path) -o \(icns.path)")
}
