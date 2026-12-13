import SwiftUI

enum AppThemeColors {
    static let tealPrimary = Color(red: 0.05, green: 0.58, blue: 0.53)
    static let tealDark = Color(red: 0.08, green: 0.72, blue: 0.65)
    static let statusOnline = Color(red: 0.06, green: 0.73, blue: 0.51)
    static let statusOffline = Color(red: 0.94, green: 0.27, blue: 0.27)
    static let statusIdle = Color(red: 0.96, green: 0.62, blue: 0.04)
    static let statusCharging = Color(red: 0.23, green: 0.51, blue: 0.96)
    static let cyanGlow = Color(red: 0.0, green: 0.90, blue: 1.0)
}

struct Spatial3DCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    var cornerRadius: CGFloat = 22
    var elevation: CGFloat = 6
    @ViewBuilder var content: () -> Content

    var body: some View {
        let isDark = colorScheme == .dark
        let bgColors = isDark
            ? [Color(red: 0.13, green: 0.19, blue: 0.28), Color(red: 0.09, green: 0.13, blue: 0.20), Color(red: 0.06, green: 0.09, blue: 0.15)]
            : [Color.white, Color(red: 0.97, green: 0.98, blue: 0.99), Color(red: 0.94, green: 0.95, blue: 0.97)]

        let topBorder = isDark ? Color.white.opacity(0.18) : Color.white.opacity(0.95)
        let bottomBorder = isDark ? Color.black.opacity(0.45) : Color.black.opacity(0.08)

        content()
            .background(
                LinearGradient(colors: bgColors, startPoint: .top, endPoint: .bottom)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [topBorder, Color.white.opacity(0.12), bottomBorder], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: isDark ? AppThemeColors.cyanGlow.opacity(0.08) : Color.black.opacity(0.08),
                radius: elevation,
                x: 0,
                y: elevation * 0.6
            )
    }
}

struct Spatial3DSphereOrb: View {
    var size: CGFloat = 28
    var baseColor: Color = AppThemeColors.statusOnline
    var isPulsing: Bool = true

    @State private var pulse = false

    var body: some View {
        ZStack {
            // Contact shadow
            Ellipse()
                .fill(Color.black.opacity(0.25))
                .frame(width: size * 0.8, height: size * 0.3)
                .offset(y: size * 0.35)

            // Outer glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [baseColor.opacity(isPulsing ? (pulse ? 0.55 : 0.25) : 0.3), .clear],
                        center: .center,
                        startRadius: 1,
                        endRadius: size * (pulse ? 0.85 : 0.65)
                    )
                )
                .frame(width: size * 1.4, height: size * 1.4)

            // Volumetric 3D sphere
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.95), baseColor, baseColor.opacity(0.45)],
                        center: UnitPoint(x: 0.32, y: 0.32),
                        startRadius: 1,
                        endRadius: size * 0.65
                    )
                )
                .frame(width: size * 0.78, height: size * 0.78)

            // Specular highlight
            Circle()
                .fill(Color.white.opacity(0.85))
                .frame(width: size * 0.2, height: size * 0.2)
                .offset(x: -size * 0.16, y: -size * 0.16)
        }
        .frame(width: size, height: size)
        .onAppear {
            if isPulsing {
                withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
        }
    }
}

struct Spatial3DCylinderBattery: View {
    var batteryLevel: Int
    var isCharging: Bool
    @State private var shimmer = false

    private var fillColor: Color {
        if isCharging { return AppThemeColors.statusCharging }
        if batteryLevel <= 20 { return AppThemeColors.statusOffline }
        if batteryLevel <= 45 { return AppThemeColors.statusIdle }
        return AppThemeColors.statusOnline
    }

    var body: some View {
        GeometryReader { geo in
            let level = max(0, min(100, batteryLevel))
            let tipWidth: CGFloat = 8
            let cellWidth = max(0, geo.size.width - tipWidth - 4)
            let height = geo.size.height
            let pad: CGFloat = 3.5
            let innerWidth = max(0, (cellWidth - pad * 2) * CGFloat(level) / 100.0)
            let innerHeight = max(0, height - pad * 2)

            HStack(spacing: 2) {
                ZStack(alignment: .leading) {
                    // Outer dark metallic-glass groove
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.04, green: 0.07, blue: 0.13), Color(red: 0.12, green: 0.16, blue: 0.23), Color(red: 0.06, green: 0.09, blue: 0.16)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: .black.opacity(0.22), radius: 4, x: 1, y: 3)

                    // Liquid energy fill
                    if innerWidth > 0 {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.65), fillColor.opacity(0.95), fillColor, fillColor.opacity(0.5)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: innerWidth, height: innerHeight)
                            .padding(.leading, pad)
                            .overlay(alignment: .leading) {
                                if isCharging {
                                    Circle()
                                        .fill(Color.white.opacity(0.45))
                                        .frame(width: innerHeight * 0.9, height: innerHeight * 0.9)
                                        .offset(x: shimmer ? max(0, innerWidth - innerHeight) : pad)
                                }
                            }
                    }

                    // Glass top glare
                    Capsule()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.4), .clear, Color.black.opacity(0.4)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                }
                .frame(width: cellWidth, height: height)

                // Positive terminal knob
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.58, green: 0.64, blue: 0.72), Color(red: 0.28, green: 0.33, blue: 0.41)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: tipWidth, height: height * 0.45)
            }
        }
        .frame(height: 36)
        .onAppear {
            if isCharging {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    shimmer = true
                }
            }
        }
    }
}

struct Spatial3DMetricCard: View {
    var title: String
    var value: String
    var subtitle: String?
    var systemIcon: String
    var accentColor: Color
    var action: (() -> Void)? = nil

    var body: some View {
        let cardContent = Spatial3DCard(cornerRadius: 20, elevation: 5) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [accentColor.opacity(0.3), accentColor.opacity(0.1)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                            )
                            .frame(width: 42, height: 42)
                            .shadow(color: accentColor.opacity(0.2), radius: 4, y: 2)

                        Image(systemName: systemIcon)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(accentColor)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title.uppercased())
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1.1)
                            .foregroundColor(.secondary)
                        Text(value)
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundColor(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    Spacer(minLength: 0)
                }

                if let subtitle = subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(16)
        }

        if let action = action {
            Button(action: action) {
                cardContent
            }
            .buttonStyle(.plain)
        } else {
            cardContent
        }
    }
}

struct Spatial3DRadarGrid: View {
    var hasLocation: Bool
    @State private var angle: Double = 0

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let center = CGPoint(x: w / 2, y: h / 2)
            let rx = w * 0.42
            let ry = h * 0.42

            ZStack {
                ForEach([1.0, 0.72, 0.45, 0.2], id: \.self) { scale in
                    Ellipse()
                        .stroke(AppThemeColors.cyanGlow.opacity(0.22 * scale), lineWidth: 1.2)
                        .frame(width: rx * 2 * CGFloat(scale), height: ry * 2 * CGFloat(scale))
                }

                Path { path in
                    path.move(to: CGPoint(x: center.x - rx, y: center.y))
                    path.addLine(to: CGPoint(x: center.x + rx, y: center.y))
                    path.move(to: CGPoint(x: center.x, y: center.y - ry))
                    path.addLine(to: CGPoint(x: center.x, y: center.y + ry))
                }
                .stroke(AppThemeColors.cyanGlow.opacity(0.25), lineWidth: 1)

                // Sweep line
                Path { path in
                    let rad = angle * .pi / 180.0
                    let tx = center.x + rx * CGFloat(cos(rad))
                    let ty = center.y + ry * CGFloat(sin(rad))
                    path.move(to: center)
                    path.addLine(to: CGPoint(x: tx, y: ty))
                }
                .stroke(
                    LinearGradient(colors: [AppThemeColors.cyanGlow, .clear], startPoint: .center, endPoint: .trailing),
                    lineWidth: 2
                )

                // Beacon center
                Circle()
                    .fill(hasLocation ? AppThemeColors.statusOnline : AppThemeColors.statusOffline)
                    .frame(width: 12, height: 12)
                Circle()
                    .fill(Color.white)
                    .frame(width: 5, height: 5)
            }
        }
        .frame(height: 170)
        .rotation3DEffect(.degrees(28), axis: (x: 1, y: 0, z: 0))
        .onAppear {
            withAnimation(.linear(duration: 3.6).repeatForever(autoreverses: false)) {
                angle = 360
            }
        }
    }
}
