import SwiftUI
import UIKit

struct AdminKeyManagerView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var newLabel: String = ""
    @State private var customKeyText: String = ""
    @State private var selectedRole: KeyRole = .vip
    @State private var selectedExpiryDays: Int = 30
    @State private var copiedKeyToast: Bool = false

    private let expiryOptions: [(label: String, days: Int)] = [
        ("7 ngày", 7),
        ("30 ngày", 30),
        ("90 ngày", 90),
        ("Vĩnh viễn", 0)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        createKeySection

                        if let plainKey = authViewModel.lastGeneratedPlainKey {
                            generatedKeyBanner(plainKey)
                        }

                        keyListSection
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Quản Lý Key")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Đóng") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .onAppear {
                authViewModel.refreshManagedKeys()
            }
        }
        .preferredColorScheme(.dark)
    }

    private var createKeySection: some View {
        LiquidGlassCard(cornerRadius: 22) {
            VStack(alignment: .leading, spacing: 14) {
                Text("CẤP MÃ KEY MỚI")
                    .font(.caption.weight(.semibold))
                    .tracking(0.8)
                    .foregroundColor(LiquidGlassPalette.silverMist)

                TextField("Tên gợi nhớ (VD: Key Khách VIP 01)", text: $newLabel)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.black.opacity(0.35))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
                            )
                    )

                TextField("Tùy chọn Key tự đặt (để trống để tự sinh ngẫu nhiên)", text: $customKeyText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.black.opacity(0.35))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
                            )
                    )

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Phân quyền")
                            .font(.caption)
                            .foregroundColor(LiquidGlassPalette.silverMist)
                        Picker("Quyền", selection: $selectedRole) {
                            ForEach(KeyRole.allCases, id: \.self) { role in
                                Text(role.rawValue).tag(role)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Thời hạn sử dụng")
                        .font(.caption)
                        .foregroundColor(LiquidGlassPalette.silverMist)

                    HStack(spacing: 8) {
                        ForEach(expiryOptions, id: \.days) { option in
                            let isSelected = selectedExpiryDays == option.days
                            Button {
                                selectedExpiryDays = option.days
                            } label: {
                                Text(option.label)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(isSelected ? LiquidGlassPalette.pureBlack : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(isSelected ? Color.white : Color.white.opacity(0.08))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Button {
                    let validDays: Int? = selectedExpiryDays > 0 ? selectedExpiryDays : nil
                    authViewModel.createKey(
                        label: newLabel,
                        customKey: customKeyText,
                        role: selectedRole,
                        validDays: validDays
                    )
                    newLabel = ""
                    customKeyText = ""
                    copiedKeyToast = false
                } label: {
                    Text("Tạo & Lưu Key")
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isEnabled: true))
            }
            .padding(18)
        }
    }

    private func generatedKeyBanner(_ plainKey: String) -> some View {
        LiquidGlassCard(cornerRadius: 18) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    GlassPillBadge(text: "KEY MỚI ĐÃ TẠO", highlighted: true)
                    Spacer()
                    Button {
                        UIPasteboard.general.string = plainKey
                        HapticFeedback.success()
                        copiedKeyToast = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: copiedKeyToast ? "checkmark" : "doc.on.doc")
                            Text(copiedKeyToast ? "Đã chép" : "Sao chép")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                    }
                }

                Text(plainKey)
                    .font(.system(.body, design: .monospaced).weight(.bold))
                    .foregroundColor(.white)
                    .textSelection(.enabled)

                Text("Hãy sao chép Key này gửi cho người dùng ngay; hệ thống chỉ lưu bản băm SHA-256.")
                    .font(.caption2)
                    .foregroundColor(LiquidGlassPalette.silverMist)
            }
            .padding(16)
        }
    }

    private var keyListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("DANH SÁCH KEY TRONG KÉT (\(authViewModel.managedKeys.count))")
                .font(.caption.weight(.semibold))
                .tracking(0.8)
                .foregroundColor(LiquidGlassPalette.silverMist)

            ForEach(authViewModel.managedKeys) { record in
                LiquidGlassCard(cornerRadius: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(record.label)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.white)
                                Text("\(record.maskedHint) • \(record.role.badgeTitle)")
                                    .font(.caption)
                                    .foregroundColor(LiquidGlassPalette.silverMist)
                            }

                            Spacer()

                            GlassPillBadge(text: record.status.displayLabel.uppercased(), highlighted: record.status == .active)
                        }

                        HStack(spacing: 10) {
                            if record.status == .active {
                                Button {
                                    authViewModel.toggleLock(for: record)
                                } label: {
                                    Label("Khóa Key", systemImage: "lock.fill")
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Capsule().fill(Color.white.opacity(0.10)))
                                }
                                .buttonStyle(.plain)

                                if !record.isBuiltInDefault {
                                    Button {
                                        authViewModel.revokeKey(for: record)
                                    } label: {
                                        Label("Thu hồi", systemImage: "trash.fill")
                                            .font(.caption.weight(.semibold))
                                            .foregroundColor(LiquidGlassPalette.silverMist)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(Capsule().fill(Color.white.opacity(0.06)))
                                    }
                                    .buttonStyle(.plain)
                                }
                            } else if record.status == .locked || record.status == .revoked {
                                Button {
                                    authViewModel.restoreKey(for: record)
                                } label: {
                                    Label("Mở lại", systemImage: "arrow.clockwise")
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(LiquidGlassPalette.pureBlack)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Capsule().fill(Color.white))
                                }
                                .buttonStyle(.plain)

                                if !record.isBuiltInDefault {
                                    Button {
                                        authViewModel.removeKey(for: record)
                                    } label: {
                                        Label("Xóa", systemImage: "xmark")
                                            .font(.caption.weight(.semibold))
                                            .foregroundColor(LiquidGlassPalette.silverMist)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(Capsule().fill(Color.white.opacity(0.08)))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
    }
}
