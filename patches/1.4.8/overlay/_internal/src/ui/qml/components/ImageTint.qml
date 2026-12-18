import QtQuick
import "../wallpaper"

// Lee la imagen de fondo, saca sus colores y adapta el tema a ella.
// Los colores se guardan como colores personalizados del tema, así que
// sobreviven a reinicios; al quitar la imagen se restablecen.
Item {
    id: root
    width: 48; height: 48
    x: -200; y: -200            // fuera de la vista, pero dentro de la escena para que el Canvas pinte
    property url source: theme.backgroundImage
    property bool adapt: WallpaperLayout.adaptColors
    readonly property bool dark: luminance(theme.colors.text) > 0.5
    property string pending: ""
    signal analyzed(var swatches)

    function luminance(v) { var c = Qt.color(v); return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b }
    function keyNow() { return String(source) + "|" + theme.themeName + "|" + (dark ? "d" : "l") }

    function schedule() { settle.restart() }
    onSourceChanged: schedule()
    onAdaptChanged: schedule()
    onDarkChanged: schedule()
    Connections { target: theme; function onThemeNameChanged() { root.schedule() } }
    Connections {
        target: WallpaperLayout
        function onTintKeyChanged() { if (WallpaperLayout.tintKey === "") root.schedule() }
    }
    Component.onCompleted: schedule()

    Timer {
        id: settle; interval: 350
        onTriggered: root.evaluate()
    }

    function evaluate() {
        var src = String(source)
        if (!src || !adapt) {
            if (WallpaperLayout.tintApplied) {
                WallpaperLayout.tintApplied = false
                WallpaperLayout.tintKey = ""
                WallpaperLayout.tintSwatches = ""
                theme.resetCustomization()
            }
            return
        }
        if (WallpaperLayout.tintApplied && WallpaperLayout.tintKey === keyNow()) return
        refresh()
    }

    // Vuelve a leer la imagen aunque ya estuviera aplicada (botón "Volver a leer colores")
    function refresh() {
        var src = String(source)
        if (!src) return
        pending = src
        if (!canvas.isImageLoaded(src)) canvas.loadImage(src)
        if (canvas.isImageLoaded(src)) canvas.requestPaint()   // ya estaba en caché: no llega imageLoaded
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        renderStrategy: Canvas.Immediate
        renderTarget: Canvas.Image
        onImageLoaded: if (root.pending) requestPaint()
        onPaint: {
            if (!root.pending || !isImageLoaded(root.pending)) return
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.drawImage(root.pending, 0, 0, width, height)
            var data = ctx.getImageData(0, 0, width, height).data
            root.pending = ""
            root.applyPalette(root.extract(data))
        }
    }

    function rgbToHsv(r, g, b) {
        var max = Math.max(r, g, b), min = Math.min(r, g, b), d = max - min, h = 0
        if (d > 0) {
            if (max === r) h = ((g - b) / d) % 6
            else if (max === g) h = (b - r) / d + 2
            else h = (r - g) / d + 4
            h /= 6; if (h < 0) h += 1
        }
        return { h: h, s: max === 0 ? 0 : d / max, v: max }
    }

    function extract(data) {
        var bins = [], i, n = 36
        for (i = 0; i < n; ++i) bins.push({ w: 0, r: 0, g: 0, b: 0 })
        var total = 0, sumS = 0, lr = 0, lg = 0, lb = 0
        for (i = 0; i < data.length; i += 4) {
            var r = data[i] / 255, g = data[i + 1] / 255, b = data[i + 2] / 255
            var hsv = rgbToHsv(r, g, b)
            lr += r; lg += g; lb += b; total += 1; sumS += hsv.s * hsv.v
            if (hsv.v < 0.12 || hsv.s < 0.12) continue
            var w = hsv.s * hsv.s * (0.35 + hsv.v)
            var k = Math.floor(hsv.h * n) % n
            bins[k].w += w; bins[k].r += r * w; bins[k].g += g * w; bins[k].b += b * w
        }
        // suaviza el histograma para que tonos vecinos sumen juntos
        var sm = []
        for (i = 0; i < n; ++i) sm.push(bins[(i + n - 1) % n].w * 0.5 + bins[i].w + bins[(i + 1) % n].w * 0.5)
        var best = 0
        for (i = 1; i < n; ++i) if (sm[i] > sm[best]) best = i
        var second = -1
        for (i = 0; i < n; ++i) {
            var dist = Math.min(Math.abs(i - best), n - Math.abs(i - best))
            if (dist >= 4 && sm[i] > sm[best] * 0.22 && (second < 0 || sm[i] > sm[second])) second = i
        }
        function binColor(k) {
            var acc = { w: 0, r: 0, g: 0, b: 0 }
            for (var j = -1; j <= 1; ++j) {
                var bb = bins[(k + j + n) % n]
                acc.w += bb.w; acc.r += bb.r; acc.g += bb.g; acc.b += bb.b
            }
            return acc.w > 0 ? Qt.rgba(acc.r / acc.w, acc.g / acc.w, acc.b / acc.w, 1) : Qt.rgba(0.5, 0.5, 0.5, 1)
        }
        var colorful = total > 0 && sm[best] > total * 0.015 && (sumS / total) > 0.05
        return {
            colorful: colorful,
            main: binColor(best),
            second: second >= 0 ? binColor(second) : null,
            average: Qt.rgba(lr / total, lg / total, lb / total, 1)
        }
    }

    function tone(c, s, l) {
        var hue = c.hslHue < 0 ? 0 : c.hslHue
        return Qt.hsla(hue, s, l, 1)
    }
    function hex(c) { return String(Qt.rgba(c.r, c.g, c.b, 1)) }

    function applyPalette(p) {
        var main = p.main
        var hueSat = p.colorful ? Math.min(Math.max(main.hslSaturation, 0.45), 0.85) : 0
        var second = p.second ? p.second : main
        var secSat = p.colorful ? Math.min(Math.max(second.hslSaturation, 0.45), 0.85) : 0
        var tint = p.colorful ? Math.min(hueSat, 0.42) : 0
        var c = {}
        if (dark) {
            c.primary = tone(main, hueSat, p.colorful ? 0.80 : 0.96)
            c.accent = tone(second, secSat, 0.68)
            c.background = tone(main, tint, 0.035)
            c.backgroundAlt = tone(main, tint, 0.05)
            c.surface = tone(main, tint * 0.8, 0.07)
            c.surfaceSoft = tone(main, tint * 0.7, 0.10)
            c.surfaceRaised = tone(main, tint * 0.7, 0.12)
            c.border = tone(main, tint * 0.6, 0.16)
            c.borderStrong = tone(main, tint * 0.6, 0.26)
        } else {
            c.primary = tone(main, hueSat, 0.36)
            c.accent = tone(second, secSat, 0.44)
            c.background = tone(main, tint * 0.6, 0.965)
            c.backgroundAlt = tone(main, tint * 0.6, 0.94)
            c.surface = tone(main, tint * 0.4, 0.995)
            c.surfaceSoft = tone(main, tint * 0.5, 0.95)
            c.surfaceRaised = tone(main, tint * 0.5, 0.93)
            c.border = tone(main, tint * 0.5, 0.86)
            c.borderStrong = tone(main, tint * 0.5, 0.74)
        }
        var keys = ["background", "backgroundAlt", "surface", "surfaceSoft", "surfaceRaised", "border", "borderStrong", "accent", "primary"]
        for (var i = 0; i < keys.length; ++i) theme.setCustomColor(keys[i], hex(c[keys[i]]))
        var sw = [hex(main), hex(second), hex(p.average), hex(c.primary), hex(c.surface)]
        WallpaperLayout.tintSwatches = sw.join(",")
        WallpaperLayout.tintKey = keyNow()
        WallpaperLayout.tintApplied = true
        analyzed(sw)
    }
}
