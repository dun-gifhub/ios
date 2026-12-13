import SwiftUI

struct LocationView: View {
    @ObservedObject var viewModel: MainViewModel

    private var isSharingActive: Bool {
        viewModel.telemetry.locationSharingEnabled && viewModel.telemetry.locationPermissionGranted
    }

    private var hasCoords: Bool {
        viewModel.telemetry.latitude != nil && viewModel.telemetry.longitude != nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 1. Top 3D Control Card
                Spatial3DCard(cornerRadius: 24, elevation: 8) {
                    VStack(spacing: 14) {
                        HStack {
                            Spatial3DSphereOrb(
                                size: 28,
                                baseColor: isSharingActive ? AppThemeColors.statusOnline : AppThemeColors.statusOffline,
                                isPulsing: isSharingActive
                            )
                            VStack(alignment: .leading, spacing: 2) {
                                Text("ĐỊNH VỊ KHÔNG GIAN 3D")
                                    .font(.headline.weight(.black))
                                Text("Tọa độ GPS đồng bộ đa chiều")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { viewModel.telemetry.locationSharingEnabled },
                                set: { viewModel.setLocationSharing($0) }
                            ))
                            .labelsHidden()
                        }

                        HStack {
                            Image(systemName: isSharingActive ? "location.fill" : "location.slash.fill")
                                .foregroundColor(isSharingActive ? AppThemeColors.statusOnline : .secondary)
                            Text(
                                isSharingActive ? "GPS đang truyền trực tiếp về máy chủ Web"
                                    : (!viewModel.telemetry.locationSharingEnabled ? "Chia sẻ vị trí đã tắt" : "Chưa cấp quyền vị trí hệ thống")
                            )
                            .font(.caption.weight(.bold))
                            .foregroundColor(isSharingActive ? AppThemeColors.statusOnline : .secondary)
                            Spacer()
                        }
                        .padding(12)
                        .background(isSharingActive ? AppThemeColors.statusOnline.opacity(0.12) : Color.secondary.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(20)
                }

                // 2. 3D Spatial Radar & Coordinates Card
                Spatial3DCard(cornerRadius: 24, elevation: 8) {
                    VStack(spacing: 16) {
                        HStack {
                            Text("RADAR KHÔNG GIAN BA CHIỀU (3D)")
                                .font(.system(size: 11, weight: .black))
                                .tracking(1.1)
                                .foregroundColor(AppThemeColors.tealPrimary)
                            Spacer()
                            Button {
                                Task { await viewModel.syncNow() }
                            } label: {
                                Label("Quét lại GPS", systemImage: "arrow.clockwise")
                                    .font(.caption.weight(.semibold))
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(AppThemeColors.tealPrimary)
                        }

                        Spatial3DRadarGrid(hasLocation: hasCoords)

                        if let lat = viewModel.telemetry.latitude,
                           let lng = viewModel.telemetry.longitude {
                            let acc = viewModel.telemetry.accuracy ?? 0

                            HStack(spacing: 12) {
                                CoordinateBox(label: "VĨ ĐỘ (LATITUDE)", value: String(format: "%.6f°", lat))
                                CoordinateBox(label: "KINH ĐỘ (LONGITUDE)", value: String(format: "%.6f°", lng))
                            }

                            HStack(spacing: 12) {
                                CoordinateBox(label: "ĐỘ CHÍNH XÁC", value: String(format: "± %.1f m", acc))
                                CoordinateBox(label: "TRẠNG THÁI", value: isSharingActive ? "Đang gửi" : "Lưu trữ")
                            }

                            if let mapURL = URL(string: "http://maps.apple.com/?ll=\(lat),\(lng)") {
                                Link(destination: mapURL) {
                                    Label("Xem trên Apple Maps", systemImage: "map.fill")
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14)
                                                .stroke(AppThemeColors.tealPrimary, lineWidth: 1.2)
                                        )
                                }
                            }
                        } else {
                            VStack(spacing: 8) {
                                Image(systemName: "location.slash")
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary)
                                Text("Chưa có tọa độ GPS nào được ghi nhận")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 20)
                        }
                    }
                    .padding(20)
                }

                // 3. Privacy Card
                Spatial3DCard(cornerRadius: 18, elevation: 4) {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Bảo mật & Quyền riêng tư", systemImage: "lock.shield.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppThemeColors.tealPrimary)
                        Text("Dữ liệu vị trí được mã hóa HTTPS và chỉ truyền trực tiếp đến máy chủ quản lý khi người dùng cho phép chia sẻ.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(18)
                }
            }
            .padding(18)
        }
    }
}

private struct CoordinateBox: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(.subheadline, design: .monospaced).weight(.bold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.secondary.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
