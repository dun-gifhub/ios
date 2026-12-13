import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: MainViewModel
    var onNavigateLocation: () -> Void

    @State private var showEditSheet = false
    @State private var editStudentName = ""
    @State private var editStudentId = ""
    @State private var editSchoolName = ""
    @State private var editGrade = ""
    @State private var editClassName = ""
    @State private var editParentPhone = ""
    @State private var editDeviceName = ""

    private var statusInfo: (Color, String) {
        switch viewModel.telemetry.syncStatus {
        case .online: return (AppThemeColors.statusOnline, "TRỰC TUYẾN 3D")
        case .offline: return (AppThemeColors.statusOffline, "NGOẠI TUYẾN")
        case .syncing: return (AppThemeColors.statusIdle, "ĐANG ĐỒNG BỘ")
        case .idle: return (AppThemeColors.statusIdle, "SẴN SÀNG")
        }
    }

    private var formattedLastSync: String {
        guard let date = viewModel.telemetry.lastSyncTime else { return "Chưa đồng bộ" }
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        return df.string(from: date)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 1. Minimalist 3D Hero Console
                Spatial3DCard(cornerRadius: 24, elevation: 8) {
                    VStack(spacing: 16) {
                        HStack {
                            Spatial3DSphereOrb(
                                size: 32,
                                baseColor: statusInfo.0,
                                isPulsing: viewModel.telemetry.syncStatus == .online || viewModel.telemetry.syncStatus == .syncing
                            )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(viewModel.deviceName.isEmpty ? "Thiết bị iOS" : viewModel.deviceName)
                                    .font(.title3.weight(.black))
                                let code = viewModel.deviceId.isEmpty ? viewModel.deviceUuid : viewModel.deviceId
                                Text("Mã: \(String(code.prefix(12)))...")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Text(statusInfo.1)
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(statusInfo.0)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(statusInfo.0.opacity(0.15))
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(statusInfo.0.opacity(0.4), lineWidth: 1))
                        }

                        // 3D Cylindrical Battery Module
                        let level = viewModel.telemetry.batteryLevel ?? 100
                        let charging = viewModel.telemetry.isCharging == true
                        VStack(spacing: 8) {
                            HStack {
                                Label(
                                    charging ? "NGUỒN ĐANG SẠC" : "DUNG LƯỢNG PIN 3D",
                                    systemImage: charging ? "battery.100.bolt" : "battery.100"
                                )
                                .font(.system(size: 10, weight: .bold))
                                .tracking(1)
                                .foregroundColor(.secondary)
                                Spacer()
                                Text("\(level)%")
                                    .font(.headline.weight(.black))
                            }

                            Spatial3DCylinderBattery(batteryLevel: level, isCharging: charging)
                        }
                    }
                    .padding(20)
                }

                // 2. Metrics Row
                HStack(spacing: 14) {
                    Spatial3DMetricCard(
                        title: "Mạng",
                        value: viewModel.telemetry.networkType,
                        subtitle: "Kết nối thời gian thực",
                        systemIcon: viewModel.telemetry.networkType == "NONE" ? "wifi.slash" : "wifi",
                        accentColor: viewModel.telemetry.networkType == "NONE" ? AppThemeColors.statusOffline : AppThemeColors.tealPrimary
                    )

                    Spatial3DMetricCard(
                        title: "Đồng bộ",
                        value: formattedLastSync,
                        subtitle: "Neon PostgreSQL",
                        systemIcon: "icloud.and.arrow.up.fill",
                        accentColor: AppThemeColors.statusOnline
                    ) {
                        Task { await viewModel.syncNow() }
                    }
                }

                // 3. Student & Profile 3D Card
                Spatial3DCard(cornerRadius: 22, elevation: 6) {
                    VStack(spacing: 14) {
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color.blue.opacity(0.15))
                                    .frame(width: 40, height: 40)
                                Image(systemName: "graduationcap.fill")
                                    .foregroundColor(.blue)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(viewModel.studentName)
                                    .font(.headline)
                                Text("Lớp: \(viewModel.className) • \(viewModel.grade)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button {
                                editStudentName = viewModel.studentName
                                editStudentId = viewModel.studentId
                                editSchoolName = viewModel.schoolName
                                editGrade = viewModel.grade
                                editClassName = viewModel.className
                                editParentPhone = viewModel.parentPhone
                                editDeviceName = viewModel.deviceName
                                showEditSheet = true
                            } label: {
                                Label("Sửa", systemImage: "pencil")
                                    .font(.caption.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                        }

                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("TRƯỜNG HỌC")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.secondary)
                                Text(viewModel.schoolName)
                                    .font(.caption.weight(.semibold))
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("PHỤ HUYNH")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.secondary)
                                Text(viewModel.parentPhone.isEmpty ? "Chưa có SĐT" : viewModel.parentPhone)
                                    .font(.caption.weight(.semibold))
                            }
                        }
                    }
                    .padding(18)
                }

                // 4. 3D Spatial GPS Module
                Spatial3DCard(cornerRadius: 22, elevation: 6) {
                    VStack(spacing: 14) {
                        HStack {
                            ZStack {
                                Circle()
                                    .fill(viewModel.telemetry.locationSharingEnabled ? AppThemeColors.tealPrimary : Color.secondary.opacity(0.2))
                                    .frame(width: 40, height: 40)
                                Image(systemName: "location.fill")
                                    .foregroundColor(viewModel.telemetry.locationSharingEnabled ? .white : .secondary)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(viewModel.telemetry.locationSharingEnabled ? "ĐỊNH VỊ GPS: HOẠT ĐỘNG" : "ĐỊNH VỊ GPS: ĐANG TẮT")
                                    .font(.subheadline.weight(.bold))
                                Text(viewModel.telemetry.locationSharingEnabled ? "Tọa độ không gian 3D được gửi về máy chủ" : "Tạm ngưng chia sẻ tọa độ")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { viewModel.telemetry.locationSharingEnabled },
                                set: { viewModel.setLocationSharing($0) }
                            ))
                            .labelsHidden()
                        }

                        if viewModel.telemetry.locationSharingEnabled {
                            Button(action: onNavigateLocation) {
                                Label("Khám phá bản đồ không gian 3D", systemImage: "map.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(AppThemeColors.tealPrimary)
                        }
                    }
                    .padding(18)
                }

                // 5. Minimalist 3D Action Bar
                HStack(spacing: 12) {
                    Button {
                        Task { await viewModel.syncNow() }
                    } label: {
                        HStack {
                            if viewModel.isSyncingNow {
                                ProgressView().tint(.white)
                                Text("Đang gửi...")
                            } else {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                Text("Đồng bộ ngay")
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(AppThemeColors.tealPrimary)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(viewModel.isSyncingNow)

                    Link(destination: URL(string: "https://qu-n-l-s1k1.onrender.com")!) {
                        Label("Web Render", systemImage: "safari.fill")
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(AppThemeColors.tealPrimary, lineWidth: 1.5)
                            )
                    }
                }
            }
            .padding(18)
        }
        .sheet(isPresented: $showEditSheet) {
            NavigationStack {
                Form {
                    Section("Thông tin học sinh & thiết bị") {
                        TextField("Tên học sinh", text: $editStudentName)
                        TextField("Lớp", text: $editClassName)
                        TextField("Khối", text: $editGrade)
                        TextField("Trường học", text: $editSchoolName)
                        TextField("SĐT phụ huynh", text: $editParentPhone)
                            .keyboardType(.phonePad)
                        TextField("Tên thiết bị", text: $editDeviceName)
                    }
                }
                .navigationTitle("Cập nhật hồ sơ")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Hủy") { showEditSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Lưu & Đồng bộ") {
                            showEditSheet = false
                            viewModel.updateStudentProfile(
                                studentName: editStudentName,
                                studentId: editStudentId,
                                schoolName: editSchoolName,
                                grade: editGrade,
                                className: editClassName,
                                parentPhone: editParentPhone,
                                deviceName: editDeviceName
                            )
                        }
                    }
                }
            }
        }
    }
}
