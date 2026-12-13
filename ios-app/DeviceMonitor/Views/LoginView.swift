import SwiftUI

struct LoginView: View {
    @ObservedObject var viewModel: MainViewModel
    @State private var authMode: Int = 0 // 0: Quick, 1: Login, 2: Register

    // Quick tracker fields
    @State private var studentName: String = ""
    @State private var studentId: String = ""
    @State private var schoolName: String = ""
    @State private var grade: String = ""
    @State private var className: String = ""
    @State private var parentPhone: String = ""
    @State private var deviceName: String = ""

    // Account auth fields
    @State private var fullName: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var showServerConfig: Bool = false
    @State private var apiUrl: String = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Web Sync Header Card
                Spatial3DCard(cornerRadius: 18, elevation: 4) {
                    HStack(spacing: 12) {
                        Spatial3DSphereOrb(size: 16, baseColor: AppThemeColors.statusOnline, isPulsing: true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("ĐỒNG BỘ MÁY CHỦ WEB RENDER")
                                .font(.system(size: 10, weight: .bold))
                                .tracking(1)
                                .foregroundColor(AppThemeColors.statusOnline)
                            Text("qu-n-l-s1k1.onrender.com")
                                .font(.caption.weight(.semibold))
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }

                // Hero Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AppThemeColors.tealPrimary.opacity(0.25), AppThemeColors.tealPrimary.opacity(0.08)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 72, height: 72)
                    Image(systemName: "iphone.gen3")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(AppThemeColors.tealPrimary)
                }

                VStack(spacing: 6) {
                    Text("DEVICE MONITOR")
                        .font(.title2.weight(.black))
                        .tracking(1)
                    Text(subtitleText)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                // Main Auth Form Card
                Spatial3DCard(cornerRadius: 24, elevation: 8) {
                    VStack(spacing: 16) {
                        Picker("Chế độ", selection: $authMode) {
                            Text("Kết nối nhanh").tag(0)
                            Text("Đăng nhập").tag(1)
                            Text("Đăng ký").tag(2)
                        }
                        .pickerStyle(.segmented)

                        if authMode == 0 {
                            VStack(spacing: 12) {
                                TextField("Tên học sinh", text: $studentName)
                                    .textFieldStyle(.roundedBorder)
                                HStack(spacing: 10) {
                                    TextField("Lớp", text: $className)
                                        .textFieldStyle(.roundedBorder)
                                    TextField("Khối", text: $grade)
                                        .textFieldStyle(.roundedBorder)
                                }
                                TextField("Trường học", text: $schoolName)
                                    .textFieldStyle(.roundedBorder)
                                TextField("SĐT phụ huynh", text: $parentPhone)
                                    .keyboardType(.phonePad)
                                    .textFieldStyle(.roundedBorder)
                                TextField("Tên thiết bị hiển thị", text: $deviceName)
                                    .textFieldStyle(.roundedBorder)
                            }
                        } else {
                            VStack(spacing: 12) {
                                if authMode == 2 {
                                    TextField("Họ và tên / Tên hiển thị", text: $fullName)
                                        .textFieldStyle(.roundedBorder)
                                }
                                TextField("Email tài khoản", text: $email)
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .textFieldStyle(.roundedBorder)
                                SecureField("Mật khẩu", text: $password)
                                    .textFieldStyle(.roundedBorder)
                                if authMode == 2 {
                                    SecureField("Xác nhận lại mật khẩu", text: $confirmPassword)
                                        .textFieldStyle(.roundedBorder)
                                }
                            }
                        }

                        if let error = viewModel.errorMessage, !error.isEmpty {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(10)
                                .background(Color.red.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        if let success = viewModel.successMessage, !success.isEmpty {
                            Text(success)
                                .font(.caption)
                                .foregroundColor(AppThemeColors.statusOnline)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(10)
                                .background(AppThemeColors.statusOnline.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        Button {
                            let customUrl = showServerConfig ? apiUrl : nil
                            switch authMode {
                            case 0:
                                viewModel.connectQuickTracker(
                                    studentName: studentName,
                                    studentId: studentId,
                                    schoolName: schoolName,
                                    grade: grade,
                                    className: className,
                                    parentPhone: parentPhone,
                                    deviceName: deviceName,
                                    customBaseUrl: customUrl
                                )
                            case 1:
                                viewModel.login(email: email, password: password, customBaseUrl: customUrl)
                            default:
                                viewModel.register(name: fullName, email: email, password: password, confirmPassword: confirmPassword, customBaseUrl: customUrl)
                            }
                        } label: {
                            HStack {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                    Text("Đang đồng bộ với Render...")
                                } else {
                                    Image(systemName: actionIcon)
                                    Text(actionTitle)
                                        .fontWeight(.semibold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(AppThemeColors.tealPrimary)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .disabled(viewModel.isLoading)
                    }
                    .padding(18)
                }

                // Expandable Server URL config
                Button {
                    withAnimation { showServerConfig.toggle() }
                } label: {
                    Label(
                        showServerConfig ? "Ẩn cấu hình máy chủ" : "Cấu hình địa chỉ máy chủ (Mặc định: Render)",
                        systemImage: "server.rack"
                    )
                    .font(.caption)
                }

                if showServerConfig {
                    Spatial3DCard(cornerRadius: 16, elevation: 3) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Địa chỉ API Backend")
                                .font(.caption.weight(.bold))
                            TextField("https://qu-n-l-s1k1.onrender.com", text: $apiUrl)
                                .keyboardType(.URL)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .textFieldStyle(.roundedBorder)
                            Text("Hệ thống kết nối trực tiếp với https://qu-n-l-s1k1.onrender.com và lưu trữ trên cơ sở dữ liệu Neon PostgreSQL.")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(14)
                    }
                }
            }
            .padding(20)
        }
        .onAppear {
            studentName = viewModel.studentName
            studentId = viewModel.studentId
            schoolName = viewModel.schoolName
            grade = viewModel.grade
            className = viewModel.className
            parentPhone = viewModel.parentPhone
            deviceName = viewModel.deviceName
            email = viewModel.userEmail.isEmpty ? "dungdaumoi223@gmail.com" : viewModel.userEmail
            apiUrl = viewModel.apiBaseUrl
        }
    }

    private var subtitleText: String {
        switch authMode {
        case 0: return "Kết nối nhanh & gửi báo cáo học sinh trực tiếp lên Web Render"
        case 1: return "Đăng nhập tài khoản quản trị viên / phụ huynh"
        default: return "Đăng ký tài khoản mới trên cơ sở dữ liệu Neon PostgreSQL"
        }
    }

    private var actionTitle: String {
        switch authMode {
        case 0: return "Bắt đầu đồng bộ về Web"
        case 1: return "Đăng nhập tài khoản"
        default: return "Đăng ký tài khoản"
        }
    }

    private var actionIcon: String {
        switch authMode {
        case 0: return "bolt.fill"
        case 1: return "checkmark.circle.fill"
        default: return "person.badge.plus.fill"
        }
    }
}
