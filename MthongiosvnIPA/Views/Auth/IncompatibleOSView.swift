import SwiftUI

struct IncompatibleOSView: View {
    let status: SystemCompatibilityStatus

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.06))
                    .frame(width: 96, height: 96)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    )

                Image(systemName: "exclamationmark.shield.fill")
                    .font(.system(size: 40, weight: .medium))
                    .foregroundColor(.white)
            }

            VStack(spacing: 10) {
                GlassPillBadge(text: "HỆ ĐIỀU HÀNH KHÔNG HỖ TRỢ", highlighted: false)

                Text("Mthongiosvn IPA")
                    .font(.title.bold())
                    .foregroundColor(.white)

                Text(status.reasonMessage)
                    .font(.subheadline)
                    .foregroundColor(LiquidGlassPalette.silverMist)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            }

            LiquidGlassCard(cornerRadius: 20) {
                VStack(spacing: 12) {
                    infoRow(title: "Thiết bị", value: status.deviceModelName)
                    Divider().background(Color.white.opacity(0.12))
                    infoRow(title: "Phiên bản hiện tại", value: status.osVersionString)
                    Divider().background(Color.white.opacity(0.12))
                    infoRow(title: "Phạm vi tương thích", value: "iOS 15.0 – 27.x")
                }
                .padding(18)
            }
            .padding(.horizontal, 20)

            Spacer()

            Text("Vui lòng sử dụng thiết bị chạy iOS / iPadOS từ 15.0 đến 27.x.")
                .font(.caption)
                .foregroundColor(.white.opacity(0.55))
                .padding(.bottom, 20)
        }
        .padding(.vertical, 16)
    }

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.footnote)
                .foregroundColor(LiquidGlassPalette.silverMist)
            Spacer()
            Text(value)
                .font(.footnote.weight(.semibold))
                .foregroundColor(.white)
        }
    }
}
