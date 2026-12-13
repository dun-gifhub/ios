import SwiftUI
import UIKit

@main
struct DeviceMonitorApp: App {
    @StateObject private var viewModel = MainViewModel()

    var body: some Scene {
        WindowGroup {
            Group {
                switch viewModel.currentScreen {
                case .login:
                    LoginView(viewModel: viewModel)
                case .linkDevice:
                    DeviceLinkView(viewModel: viewModel)
                case .dashboard:
                    MainTabView(viewModel: viewModel)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                viewModel.refreshState()
                if viewModel.currentScreen == .dashboard {
                    Task { await viewModel.syncNow() }
                }
            }
        }
    }
}
