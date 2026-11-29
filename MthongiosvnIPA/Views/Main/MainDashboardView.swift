import SwiftUI

struct MainDashboardView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @State private var selectedTab: Int = 0
    @State private var selectedModule: UtilityModule? = nil
    @State private var showAdminSheet: Bool = false

    private var isAdmin: Bool {
        authViewModel.currentRecord?.role == .admin
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        headerCard

                        if isAdmin {
                            adminEntryCard
                        }

                        moduleGridSection

                        sessionSecurityCard
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Mthongiosvn IPA")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if isAdmin {
                        Button {
                            showAdminSheet = true
                        } label: {
                            Image(systemName: "key.radiowaves.forward.fill")
                                .foregroundColor(.white)
                        }
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        authViewModel.logout()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Thoát")
                                .font(.footnote.weight(.medium))
                        }
                        .foregroundColor(LiquidGlassPalette.silverMist)
                    }
                }
            }
            .sheet(item: $selectedModule) { module in
                moduleDetailSheet(module)
            }
            .sheet(isPresented: $showAdminSheet) {
                AdminKeyManagerView()
                    .environmentObject(authViewModel)
            }
        }
    }

    private var headerCard: some View {
        LiquidGlassCard(cornerRadius: 24) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        GlassPillBadge(
                            text: authViewModel.currentRecord?.role.badgeTitle ?? "ĐÃ XÁC THỰC",
                            highlighted: true
                        )

                        Text(authViewModel.currentRecord?.label ?? "Phiên Làm Việc")
                            .font(.title2.bold())
                            .foregroundColor(.white)

                        Text("Mã Key: \(authViewModel.currentRecord?.maskedHint ?? "••••••••")")
                            .font(.caption)
                            .foregroundColor(LiquidGlassPalette.silverMist)
                    }

                    Spacer()

                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.08))
                            .frame(width: 52, height: 52)
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
                            )

                        Image(systemName: "sparkles")
                            .font(.title3)
                            .foregroundColor(.white)
                    }
                }

                Divider().background(Color.white.opacity(0.12))

                HStack {
                    Label("iOS 15.0 – 27.x Native", systemImage: "iphone")
                        .font(.caption.weight(.medium))
                        .foregroundColor(LiquidGlassPalette.silverMist)

                    Spacer()

                    Text(authViewModel.currentRecord?.status.displayLabel ?? "Hoạt động")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                }
            }
            .padding(20)
        }
    }

    private var adminEntryCard: some View {
        Button {
            authViewModel.refreshManagedKeys()
            showAdminSheet = true
        } label: {
            LiquidGlassCard(cornerRadius: 20) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.white.opacity(0.12))
                            .frame(width: 46, height: 46)

                        Image(systemName: "person.badge.key.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bảng Điều Khiển Quản Trị Key")
                            .font(.headline)
                            .foregroundColor(.white)

                        Text("Tạo Key mới, khóa tạm thời, mở khóa hoặc thu hồi Key")
                            .font(.caption)
                            .foregroundColor(LiquidGlassPalette.silverMist)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(LiquidGlassPalette.silverMist)
                }
                .padding(16)
            }
        }
        .buttonStyle(.plain)
    }

    private var moduleGridSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("MÔ-ĐUN TIỆN ÍCH NỘI BỘ")
                    .font(.caption.weight(.semibold))
                    .tracking(0.8)
                    .foregroundColor(LiquidGlassPalette.silverMist)
                Spacer()
                Text("\(UtilityModule.defaultModules.count) mô-đun")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.55))
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                ForEach(UtilityModule.defaultModules) { module in
                    Button {
                        HapticFeedback.impact()
                        selectedModule = module
                    } label: {
                        LiquidGlassCard(cornerRadius: 20) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: module.iconName)
                                        .font(.title3)
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text(module.metricValue)
                                        .font(.caption2.weight(.semibold))
                                        .foregroundColor(LiquidGlassPalette.silverMist)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(module.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundColor(.white)
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)

                                    Text(module.subtitle)
                                        .font(.caption2)
                                        .foregroundColor(LiquidGlassPalette.silverMist)
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)
                                }

                                Spacer(minLength: 0)

                                Text(module.statusText)
                                    .font(.caption2.weight(.medium))
                                    .foregroundColor(.white.opacity(0.85))
                            }
                            .frame(maxWidth: .infinity, minHeight: 148, alignment: .topLeading)
                            .padding(14)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var sessionSecurityCard: some View {
        LiquidGlassCard(cornerRadius: 18) {
            HStack(spacing: 12) {
                Image(systemName: "lock.icloud.fill")
                    .font(.title3)
                    .foregroundColor(.white)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Hoạt Động Độc Lập Không Cần WebView")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(.white)
                    Text("Toàn bộ giao diện và logic xác thực chạy thuần SwiftUI trên thiết bị.")
                        .font(.caption)
                        .foregroundColor(LiquidGlassPalette.silverMist)
                }
            }
            .padding(16)
        }
    }

    private func moduleDetailSheet(_ module: UtilityModule) -> some View {
        ZStack {
            LiquidGlassBackground()

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    GlassPillBadge(text: module.category.uppercased(), highlighted: true)
                    Spacer()
                    Button {
                        selectedModule = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(LiquidGlassPalette.silverMist)
                    }
                }

                Text(module.title)
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Text(module.detailDescription)
                    .font(.body)
                    .foregroundColor(LiquidGlassPalette.silverMist)

                LiquidGlassCard(cornerRadius: 18) {
                    VStack(spacing: 10) {
                        HStack {
                            Text("Trạng thái")
                                .foregroundColor(LiquidGlassPalette.silverMist)
                            Spacer()
                            Text(module.statusText)
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                        }
                        Divider().background(Color.white.opacity(0.12))
                        HStack {
                            Text("Thông số")
                                .foregroundColor(LiquidGlassPalette.silverMist)
                            Spacer()
                            Text(module.metricValue)
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                        }
                    }
                    .font(.footnote)
                    .padding(16)
                }

                Spacer()

                Button {
                    HapticFeedback.success()
                    selectedModule = nil
                } label: {
                    Text("Hoàn Tất Kiểm Tra")
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isEnabled: true))
            }
            .padding(22)
        }
        .preferredColorScheme(.dark)
    }
}
