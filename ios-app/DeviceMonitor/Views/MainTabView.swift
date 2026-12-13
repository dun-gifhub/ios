import SwiftUI

struct MainTabView: View {
    @ObservedObject var viewModel: MainViewModel

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Group {
                    if viewModel.selectedTab == 0 {
                        HomeView(viewModel: viewModel) {
                            viewModel.selectedTab = 1
                        }
                    } else {
                        LocationView(viewModel: viewModel)
                    }
                }
                .padding(.bottom, 76)

                // Minimalist 3D Spatial Floating Pill Navigation Bar
                HStack(spacing: 8) {
                    Minimalist3DTabItem(
                        selected: viewModel.selectedTab == 0,
                        icon: "house.fill",
                        label: "Tổng quan"
                    ) {
                        viewModel.selectedTab = 0
                    }

                    Minimalist3DTabItem(
                        selected: viewModel.selectedTab == 1,
                        icon: "location.fill",
                        label: "Vị trí 3D"
                    ) {
                        viewModel.selectedTab = 1
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.12, green: 0.16, blue: 0.23), Color(red: 0.06, green: 0.09, blue: 0.16)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(Color.white.opacity(0.22), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
                .padding(.bottom, 12)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 10) {
                        Spatial3DSphereOrb(
                            size: 18,
                            baseColor: viewModel.telemetry.isCharging == true ? AppThemeColors.statusCharging : AppThemeColors.statusOnline,
                            isPulsing: true
                        )
                        VStack(alignment: .leading, spacing: 1) {
                            Text(viewModel.selectedTab == 0 ? "DEVICE MONITOR" : "GPS SPATIAL RADAR")
                                .font(.system(size: 14, weight: .black))
                                .tracking(1)
                            Text(viewModel.selectedTab == 0 ? "Không gian giám sát thiết bị 3D" : "Không gian định vị ba chiều")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                        }
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    if viewModel.selectedTab == 0 {
                        Button {
                            Task { await viewModel.syncNow() }
                        } label: {
                            if viewModel.isSyncingNow {
                                ProgressView()
                            } else {
                                Image(systemName: "arrow.clockwise")
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct Minimalist3DTabItem: View {
    let selected: Bool
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(label)
                    .font(.system(size: 13, weight: selected ? .bold : .medium))
            }
            .foregroundColor(selected ? .white : Color(red: 0.58, green: 0.64, blue: 0.72))
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                Group {
                    if selected {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [AppThemeColors.tealPrimary, Color(red: 0.06, green: 0.46, blue: 0.43)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1))
                    } else {
                        Color.clear
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }
}
