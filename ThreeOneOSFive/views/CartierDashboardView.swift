import SwiftUI
import UIKit

struct CartierDashboardView: View {
    @Binding var showSettings: Bool
    @State private var selectedEssential = 0
    @Binding var selectedCategory: Int

    private let cyan = Color(red: 0.55, green: 0.06, blue: 0.09)
    private let categories: [(String, String)] = [
        ("HS", "scope"),
        ("HS MÁS ANTENA", "dot.scope"),
        ("HOLO ARM", "sparkles"),
    ]

    var body: some View {
        ZStack {
            GeometryReader { proxy in
                Group {
                    if let image = UIImage(named: "CartierWallpaper") {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        Color(red: 0.015, green: 0.015, blue: 0.02)
                    }
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
                .overlay(Color.black.opacity(0.72))
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 17) {
                        categorySection
                        patchContent
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 6)
                    .padding(.bottom, 18)
                }
            }
        }
        .background(Color.black)
    }

    private var header: some View {
        HStack(spacing: 11) {
            AppLogo(size: 42)
            VStack(alignment: .leading, spacing: 2) {
                Text("WADE SYSTEM")
                    .font(.system(size: 22, weight: .black, design: .serif))
                    .tracking(3)
                    .foregroundStyle(cyan)
                Text("PANEL DE CONTROL · gg/c4rtier")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.3)
                    .foregroundStyle(cyan.opacity(0.72))
            }
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(cyan)
                    .frame(width: 43, height: 43)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().stroke(cyan.opacity(0.55), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Configuración")
        }
        .padding(.vertical, 5)
    }

    private var editionCard: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 7) {
                Text("FREE FIRE TH")
                    .font(.system(size: 10, weight: .heavy, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(cyan)
                Text(selectedEssential == 0 ? "FREE FIRE" : "FREE FIRE MAX")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .foregroundStyle(cyan)
                Text("Configuración del panel")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(cyan.opacity(0.72))
            }
            Spacer()
            Image(systemName: "scope")
                .font(.system(size: 31, weight: .light))
                .foregroundStyle(cyan)
                .frame(width: 70, height: 70)
                .background(cyan.opacity(0.12), in: Circle())
                .overlay(Circle().stroke(cyan.opacity(0.45), lineWidth: 1))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(cyan.opacity(0.55), lineWidth: 1))
    }

    private var statusRow: some View {
        HStack {
            Circle().fill(Color.green).frame(width: 8, height: 8)
            Text("Sistema WADE")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(cyan.opacity(0.78))
            Spacer()
            Text("SESIÓN ACTIVA")
                .font(.system(size: 10, weight: .heavy, design: .monospaced))
                .tracking(1)
                .foregroundStyle(cyan)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 12)
        .background(Color.black.opacity(0.20), in: Capsule())
        .overlay(Capsule().stroke(cyan.opacity(0.28), lineWidth: 1))
    }

    private var essentialPicker: some View {
        HStack(spacing: 7) {
            essentialButton("FREE FIRE TH", index: 0)
            essentialButton("FREE FIRE MAX", index: 1)
        }
        .padding(5)
        .background(Color.black.opacity(0.22), in: Capsule())
        .overlay(Capsule().stroke(cyan.opacity(0.35), lineWidth: 1))
    }

    private func essentialButton(_ title: String, index: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedEssential = index
                selectedCategory = 0
            }
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .heavy, design: .monospaced))
                .tracking(0.7)
                .foregroundStyle(selectedEssential == index ? .black : Color(red: 0.55, green: 0.06, blue: 0.09).opacity(0.78))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background {
                    if selectedEssential == index {
                        Capsule().fill(cyan)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("CATEGORÍAS")
                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                    .tracking(2.3)
                    .foregroundStyle(cyan.opacity(0.78))
                Spacer()
                Text("3 OPCIONES")
                    .font(.system(size: 10, weight: .heavy, design: .monospaced))
                    .foregroundStyle(cyan)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 9), count: 3), spacing: 8) {
                ForEach(categories.indices, id: \.self) { index in
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            selectedCategory = index
                        }
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: categories[index].1)
                                .font(.system(size: 13, weight: .semibold))
                            Text(categories[index].0)
                                .font(.system(size: 9, weight: .heavy, design: .rounded))
                                .tracking(0.35)
                                .lineLimit(2)
                                .minimumScaleFactor(0.72)
                                .multilineTextAlignment(.center)
                                .frame(height: 23)
                        }
                        .foregroundStyle(selectedCategory == index ? .black : cyan)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            selectedCategory == index ? cyan : Color.black.opacity(0.22),
                            in: RoundedRectangle(cornerRadius: 17)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 17)
                                .stroke(cyan.opacity(selectedCategory == index ? 0.95 : 0.42), lineWidth: 1)
                        )
                        .shadow(color: selectedCategory == index ? cyan.opacity(0.24) : .clear, radius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selectedCategory == index ? .isSelected : [])
                }
            }
        }
    }

    @ViewBuilder
    private var patchContent: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(categories[selectedCategory].0)
                    .font(.system(size: 13, weight: .heavy, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(cyan)
                Spacer()
            }
            if selectedCategory < 2 {
                if selectedCategory == 0 {
                    Text("HS")
                        .font(.system(size: 13, weight: .heavy, design: .monospaced))
                        .foregroundStyle(cyan)
                    PatchProjectsView(categoryFilter: 0)
                    Text("HS Salas")
                        .font(.system(size: 13, weight: .heavy, design: .monospaced))
                        .foregroundStyle(cyan)
                        .padding(.top, 8)
                    PatchProjectsView(categoryFilter: 2)
                } else {
                    PatchProjectsView(categoryFilter: selectedCategory)
                }
            } else {
                Text("No hay patches asignados.")
                    .foregroundStyle(cyan.opacity(0.68))
                    .padding(17)
            }
        }
    }

}
