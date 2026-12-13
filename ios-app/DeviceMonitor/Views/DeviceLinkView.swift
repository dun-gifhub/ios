import SwiftUI
import UIKit

struct DeviceLinkView: View {
    @ObservedObject var viewModel: MainViewModel
    @State private var deviceName: String = ""
    @State private var studentName: String = ""
    @State private var schoolName: String = ""
    @State private var className: String = ""
    @State private var parentPhone: String = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(AppThemeColors.tealPrimary.opacity(0.15))
                        .frame(width: 72, height: 72)
                    Image(systemName: "iphone.and.arrow.forward")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(AppThemeColors.tealPrimary)
                }

                VStack(spacing: 6) {
                    Text("Liên kết thiết bị")
                        .font(.title2.weight(.bold))
                    Text("Đăng ký thiết bị vào tài khoản \(viewModel.userEmail) và đồng bộ với Web Render")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                Spatial3DCard(cornerRadius: 24, elevation: 8) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("THÔNG TIN HỌC SINH & THIẾT BỊ")
                            .font(.caption.weight(.bold))
                            .foregroundColor(AppThemeColors.tealPrimary)

                        TextField("Tên học sinh", text: $studentName)
                            .textFieldStyle(.roundedBorder)

                        HStack(spacing: 10) {
                            TextField("Lớp", text: $className)
                                .textFieldStyle(.roundedBorder)
                            TextField("SĐT phụ huynh", text: $parentPhone)
                                .keyboardType(.phonePad)
                                .textFieldStyle(.roundedBorder)
                        }

                        TextField("Trường học", text: $schoolName)
                            .textFieldStyle(.roundedBorder)

                        TextField("Tên thiết bị hiển thị", text: $deviceName)
                            .textFieldStyle(.roundedBorder)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("MÃ ĐỊNH DANH DUY NHẤT (UUID)")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(AppThemeColors.tealPrimary)
                            Text(viewModel.deviceUuid)
                                .font(.system(.caption, design: .monospaced))
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.secondary.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Thiết bị: \(UIDevice.current.model) • iOS \(UIDevice.current.systemVersion)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }

                        if let err = viewModel.errorMessage, !err.isEmpty {
                            Text(err)
                                .font(.caption)
                                .foregroundColor(.red)
                        }

                        Button {
                            viewModel.registerDevice(
                                name: deviceName,
                                studentName: studentName,
                                schoolName: schoolName,
                                className: className,
                                parentPhone: parentPhone
                            )
                        } label: {
                            HStack {
                                if viewModel.isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("Liên kết thiết bị & Bắt đầu giám sát")
                                        .fontWeight(.semibold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(AppThemeColors.tealPrimary)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(viewModel.isLoading)
                    }
                    .padding(20)
                }

                Button("Đăng xuất tài khoản khác", role: .destructive) {
                    viewModel.logout()
                }
                .font(.subheadline)
            }
            .padding(24)
        }
        .onAppear {
            deviceName = viewModel.deviceName
            studentName = viewModel.studentName
            schoolName = viewModel.schoolName
            className = viewModel.className
            parentPhone = viewModel.parentPhone
        }
    }
}
