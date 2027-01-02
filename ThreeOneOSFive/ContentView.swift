import SwiftUI
import UIKit
import PhotosUI
import ImageIO

struct ContentView: View {
    @EnvironmentObject private var patchDraftCoordinator: PatchDraftCoordinator
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var licenseManager: HellsLicenseManager
    @State private var selectedCategory = 0
    @Namespace private var categoryBubbleAnimation
    @State private var categoriesVisible = true
    @State private var categoryHideTask: Task<Void, Never>?
    @State private var arrowFloatUp = false
    @AppStorage("WADE.ui.accent") private var accentIndex = 0
    @State private var showPalette = false
    @State private var showBannerPicker = false
    @AppStorage("PRIVATE.banner.selected") private var selectedBanner = "Money - banner"
    private var accent: Color { WadePalette.colors[WadePalette.colors.indices.contains(accentIndex) ? accentIndex : 0].color }
    private var selectedBannerGIFName: String {
        switch selectedBanner {
        case "Private - banner": return "Evergarden2Banner"
        case "Naruto - black": return "DopeBlackBanner"
        case "Why - white": return "DopeWhiteBanner"
        case "Brigs - banner": return "EyesBanner"
        default: return "Evergarden1Banner"
        }
    }
    @State private var filesSession = FilesTabSession()
    @AppStorage(FeatureVisibility.cleanerStorageKey) private var cleanerEnabled = true
    @AppStorage(FeatureVisibility.wallpapersStorageKey) private var wallpapersEnabled = true
    @AppStorage("CARTIER.appearance.dark") private var isDarkAppearance = true
    @AppStorage("CARTIER.profile.photo") private var profilePhotoBase64 = ""
    @State private var selectedProfilePhoto: PhotosPickerItem?
    @State private var profileImage: UIImage?
    @State private var showLicenseKey = false
    @State private var selectedGame = "Free Fire"
    @State private var hologramToast: String?

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedCategory {
                case 0: functionsView
                case 1: partidasView
                case 2: bypassView
                default: configuracionView
                }
            }
            // Reserve only transparent layout space for the floating navigation.
            // This keeps the final cards reachable without creating a backing panel.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear
                    .frame(height: categoriesVisible ? 78 : 25)
                    .allowsHitTesting(false)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Overlay navigation directly on the app canvas. It is not a row in
            // a parent stack and has no rectangular/background surface of its own.
            bottomNavigation
                .frame(maxWidth: .infinity)
                .background(.clear)
                .zIndex(10)
        }
        // Keep the complete app shell constrained to the device's proposed width.
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Keep the original near-black app canvas continuous through the safe areas.
        // Accent colors remain on controls; they must not create a second panel behind navigation.
        .background {
            Group {
                if isDarkAppearance {
                    Color(red: 0.012, green: 0.016, blue: 0.035)
                } else {
                    Color(uiColor: .systemGroupedBackground)
                }
            }
            .ignoresSafeArea()
        }
        .preferredColorScheme(isDarkAppearance ? .dark : .light)
        .tint(accent)
        .sheet(isPresented: $showPalette) { paletteSheet }
        .sheet(isPresented: $showBannerPicker) { bannerPickerSheet }
        .onChange(of: patchDraftCoordinator.request?.id) { id in
            if id != nil { selectedCategory = 0 }
        }
        .onChange(of: patchDraftCoordinator.importRequest?.id) { id in
            if id != nil { selectedCategory = 0; scheduleCategoryAutoHide() }
        }
        .onAppear { scheduleCategoryAutoHide() }
        .onChange(of: selectedCategory) { _ in scheduleCategoryAutoHide() }
        .simultaneousGesture(TapGesture().onEnded { scheduleCategoryAutoHide() })
        .simultaneousGesture(DragGesture(minimumDistance: 8).onEnded { _ in scheduleCategoryAutoHide() })
        .onDisappear { categoryHideTask?.cancel() }
    }

    @MainActor
    private func scheduleCategoryAutoHide() {
        categoryHideTask?.cancel()
        guard categoriesVisible else { return }
        categoryHideTask = Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.38, dampingFraction: 0.84)) {
                categoriesVisible = false
            }
        }
    }

    private var functionsView: some View {
        PatchProjectsView(header: AnyView(brandHeader), clearBackground: true)
        .overlay(alignment: .top) {
            if let hologramToast {
                Text(hologramToast)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(.black.opacity(0.9), in: Capsule())
                    .padding(.horizontal, 20)
                    .allowsHitTesting(false)
            }
        }
    }

    private var paletteSheet: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 18) {
                    ForEach(WadePalette.colors.indices, id: \.self) { index in
                        Button {
                            accentIndex = index
                        } label: {
                            VStack(spacing: 6) {
                                Circle().fill(WadePalette.colors[index].color)
                                    .frame(width: 44, height: 44)
                                    .overlay {
                                        if accentIndex == index {
                                            Image(systemName: "checkmark")
                                                .foregroundStyle(.white)
                                        }
                                    }
                                Text(WadePalette.colors[index].name)
                                    .font(.caption)
                                    .foregroundStyle(.primary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
            .navigationTitle("Interface Color")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showPalette = false }
                }
            }
        }
    }

    private var bannerPickerSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text("Choose the banner displayed at the top of the home screen.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                ForEach(["Money - banner", "Private - banner", "Naruto - black", "Why - white", "Brigs - banner"], id: \.self) { name in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedBanner = name
                        }
                        showBannerPicker = false
                    } label: {
                        HStack(spacing: 12) {
                            AnimatedGIFBanner(name: bannerGIFName(for: name))
                                .frame(width: 96, height: 54)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                            Text(name)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.primary)
                            Spacer(minLength: 4)
                            if selectedBanner == name {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(accent)
                            }
                        }
                        .padding(10)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 13))
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
            }
            .padding(18)
            .navigationTitle("Home Banner")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showBannerPicker = false } } }
        }
        .presentationDetents([.medium, .large])
    }

    private func bannerGIFName(for selection: String) -> String {
        switch selection {
        case "Private - banner": return "Evergarden2Banner"
        case "Naruto - black": return "DopeBlackBanner"
        case "Why - white": return "DopeWhiteBanner"
        case "Brigs - banner": return "EyesBanner"
        default: return "Evergarden1Banner"
        }
    }

    private var brandHeader: some View {
        // Measure the available width first, then inset the GIF inside that width.
        // The inset must not be added after the aspect-ratio calculation, or the
        // resulting header can become wider than its ScrollView viewport.
        GeometryReader { geometry in
            let bannerWidth = max(0, geometry.size.width - 36)
            AnimatedGIFBanner(name: selectedBannerGIFName)
                .frame(width: bannerWidth, height: geometry.size.height)
                .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous).stroke(Color.white.opacity(0.14), lineWidth: 1))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(2.13, contentMode: .fit)
        .padding(.top, 5)
        .padding(.bottom, 5)
        .accessibilityLabel("PRIVATE")
    }

    private var bottomNavigation: some View {
        VStack(spacing: 2) {
            if categoriesVisible {
                HStack(spacing: 5) {
                    categoryButton(title: "Functions", symbol: "square.grid.2x2.fill", index: 0)
                    categoryButton(title: "Games", symbol: "gamecontroller.fill", index: 1)
                    categoryButton(title: "Bypass", symbol: "eye.slash.fill", index: 2)
                    categoryButton(title: "Info", symbol: "info.circle.fill", index: 3)
                }
                .padding(5)
                // The gradient is the capsule's only surface. Do not place a
                // separate Material panel behind the floating navigation.
                .background { Capsule().fill(LinearGradient(colors: [accent.opacity(0.22), Color.white.opacity(0.045), accent.opacity(0.13)], startPoint: .topLeading, endPoint: .bottomTrailing)) }
                .overlay(Capsule().stroke(LinearGradient(colors: [Color.white.opacity(0.42), accent.opacity(0.30), Color.white.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
                .shadow(color: accent.opacity(0.16), radius: 18, y: 7)
                .shadow(color: .black.opacity(0.22), radius: 14, y: 6)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            if !categoriesVisible {
                Button {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                        categoriesVisible = true
                    }
                    scheduleCategoryAutoHide()
                } label: {
                    VStack(spacing: -5) {
                        Image(systemName: "chevron.up")
                        Image(systemName: "chevron.up")
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(isDarkAppearance ? Color.white.opacity(0.82) : Color.black.opacity(0.82))
                    .frame(width: 34, height: 17)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .offset(y: arrowFloatUp ? -3 : 3)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
                        arrowFloatUp = true
                    }
                }
                .onDisappear {
                    arrowFloatUp = false
                }
                .accessibilityLabel("Show categories")
            }
        }
        // The navigation host is deliberately transparent. The only visible
        // surface is the floating Capsule above; the app's root canvas remains
        // the sole background behind it.
        .background(Color.clear)
        .padding(.horizontal, 22)
        .padding(.top, 5)
        .padding(.bottom, 3)
        .animation(.spring(response: 0.38, dampingFraction: 0.82), value: categoriesVisible)
    }

    private func categoryButton(title: String, symbol: String, index: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) { selectedCategory = index }
            scheduleCategoryAutoHide()
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 18, weight: .semibold))
                Text(title).font(.system(size: 11, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background {
                if selectedCategory == index {
                    // The selection bubble is intentionally neutral and translucent.
                    // Theme changes affect the outer floating capsule, never this bubble.
                    Capsule()
                        // A true glass bubble: blurred material is clipped to
                        // the moving capsule, never painted as a panel behind
                        // the navigation. It stays neutral when the theme changes.
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Capsule().fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.24),
                                        Color.white.opacity(0.09),
                                        Color.white.opacity(0.035)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        }
                        .overlay {
                            Capsule().stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.62), Color.white.opacity(0.16)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                        }
                        .shadow(color: Color.white.opacity(0.13), radius: 7, y: -1)
                        .shadow(color: Color.black.opacity(0.24), radius: 6, y: 3)
                        .matchedGeometryEffect(id: "private.category.bubble", in: categoryBubbleAnimation)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selectedCategory == index ? .isSelected : [])
    }

    private var partidasView: some View {
        ScrollView { PatchProjectsView(partidasOnly: true) }
    }

    private var bypassView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("BYPASS")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .padding(.top, 8)
                visualOption("Clear analysis and improvements", detail: "Bypass")
                visualOption("Clear sysdiagnose", detail: "Bypass")
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private func showHologramToast(_ message: String) {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            hologramToast = message
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_800_000_000)
            guard hologramToast == message else { return }
            withAnimation(.easeOut(duration: 0.22)) { hologramToast = nil }
        }
    }

    private func visualOption(_ title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 16, weight: .semibold))
                Text(detail).font(.system(size: 13, weight: .medium)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            WadeSwitch(isOn: .constant(false), accent: accent, label: title)
                .disabled(true)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background { PrivateChamferedCard(cut: 22).fill(.ultraThinMaterial) }
        .background { PrivateChamferedCard(cut: 22).fill(LinearGradient(colors: [accent.opacity(0.20), Color.white.opacity(0.055), accent.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing)) }
        .clipShape(PrivateChamferedCard(cut: 22))
        .overlay(PrivateChamferedCard(cut: 22).stroke(Color.white.opacity(0.24), lineWidth: 1))
        .shadow(color: accent.opacity(0.12), radius: 12, y: 5)
    }

    private var configuracionView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("INFO")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .padding(.top, 8)

                HStack(spacing: 14) {
                    PhotosPicker(selection: $selectedProfilePhoto, matching: .images) {
                        Group {
                            if let profileImage {
                                Image(uiImage: profileImage).resizable().scaledToFill()
                            } else if !profilePhotoBase64.isEmpty,
                                      let data = Data(base64Encoded: profilePhotoBase64),
                                      let image = UIImage(data: data) {
                                Image(uiImage: image).resizable().scaledToFill()
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .resizable().scaledToFit().padding(5)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(width: 70, height: 70)
                        .clipShape(Circle())
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        Text("PRIVATE").font(.system(size: 17, weight: .semibold))
                        Text(licenseManager.expiresAt.map { $0.formatted(date: .numeric, time: .shortened) } ?? "Lifetime license")
                            .font(.system(size: 12, weight: .medium)).foregroundStyle(.secondary)
                        TimelineView(.periodic(from: .now, by: 1)) { context in
                            Text(licenseManager.expiresAt.map { remainingTime(until: $0, now: context.date) } ?? "Licencia activa")
                        }
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                    }
                    Spacer(minLength: 0)
                    HStack(spacing: 8) {
                        Button { showPalette = true } label: {
                            Image(systemName: "paintpalette.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(width: 38, height: 38)
                                .background(accent.opacity(0.22), in: Circle())
                                .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Choose color theme")
                        Button { showBannerPicker = true } label: {
                            Image(systemName: "photo.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(width: 38, height: 38)
                                .background(accent.opacity(0.16), in: Circle())
                                .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Choose banner")
                    }
                }
                .padding(16)
                .background { PrivateChamferedCard(cut: 22).fill(.ultraThinMaterial) }
                .background { PrivateChamferedCard(cut: 22).fill(accent.opacity(0.14)) }
                .clipShape(PrivateChamferedCard(cut: 22))
                .overlay(PrivateChamferedCard(cut: 22).stroke(Color.white.opacity(0.22), lineWidth: 1))

                infoCard(title: "ACCOUNT STATUS", rows: [("checkmark.circle.fill", "Status", licenseManager.isLicensed ? "Active" : "Inactive")])

                VStack(alignment: .leading, spacing: 16) {
                    Text("LICENSE").font(.system(size: 13, weight: .bold, design: .rounded)).tracking(2)
                    HStack(spacing: 12) {
                        Image(systemName: "key.fill").foregroundStyle(.secondary).frame(width: 22)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Key").font(.system(size: 13)).foregroundStyle(.secondary)
                            Text(licenseManager.storedLicenseKey.map { showLicenseKey ? $0 : String(repeating: "•", count: max(10, min($0.count, 24))) } ?? "Unavailable")
                                .font(.system(size: 16, weight: .semibold, design: .rounded).monospaced())
                                .lineLimit(1).minimumScaleFactor(0.65)
                        }
                        Spacer(minLength: 0)
                        Button { showLicenseKey.toggle() } label: {
                            Image(systemName: showLicenseKey ? "eye" : "eye.slash")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    licenseInfoRow("calendar", "Valid until", licenseManager.expiresAt?.formatted(date: .numeric, time: .standard) ?? "Lifetime")
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        licenseInfoRow("clock.fill", "Time remaining", licenseManager.expiresAt.map { remainingTime(until: $0, now: context.date) } ?? "Lifetime")
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background { PrivateChamferedCard(cut: 22).fill(.ultraThinMaterial) }
                .background { PrivateChamferedCard(cut: 22).fill(accent.opacity(0.14)) }
                .clipShape(PrivateChamferedCard(cut: 22))
                .overlay(PrivateChamferedCard(cut: 22).stroke(Color.white.opacity(0.22), lineWidth: 1))
                .shadow(color: accent.opacity(0.10), radius: 10, y: 4)

                infoCard(title: "DEVICE", rows: [
                    ("iphone", "Model", AppInfo.displayMachineName),
                    ("gearshape.fill", "iOS", "\(AppInfo.osVersion) (\(AppInfo.osBuild))"),
                    ("checkmark.circle.fill", "Compatibility", appState.isSupported ? "Compatible" : "Not compatible")
                ])

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("GAME").font(.system(size: 13, weight: .bold, design: .rounded)).tracking(2)
                        Spacer()
                        Text("\(selectedGame)" ).font(.system(size: 12, weight: .semibold)).foregroundStyle(accent)
                    }
                    HStack(spacing: 10) {
                        gameChoice("Free Fire")
                        gameChoice("Free Fire MAX")
                    }
                    Text("Select a game").font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
                }
                .padding(16)
                .background { PrivateChamferedCard(cut: 22).fill(.ultraThinMaterial) }
                .background { PrivateChamferedCard(cut: 22).fill(accent.opacity(0.14)) }
                .clipShape(PrivateChamferedCard(cut: 22))
                .overlay(PrivateChamferedCard(cut: 22).stroke(Color.white.opacity(0.22), lineWidth: 1))
                .shadow(color: accent.opacity(0.10), radius: 10, y: 4)

                Button {
                    UIPasteboard.general.string = licenseManager.storedLicenseKey
                } label: {
                    Label("Copy key", systemImage: "doc.on.doc")
                        .font(.system(size: 17, weight: .semibold))
                        .frame(maxWidth: .infinity).padding(.vertical, 17)
                        .background { PrivateChamferedCard(cut: 22).fill(.ultraThinMaterial) }
                        .background { PrivateChamferedCard(cut: 22).fill(accent.opacity(0.14)) }
                        .clipShape(PrivateChamferedCard(cut: 22))
                        .overlay(PrivateChamferedCard(cut: 22).stroke(Color.white.opacity(0.22), lineWidth: 1))
                        .shadow(color: accent.opacity(0.10), radius: 10, y: 4)
                }
                .buttonStyle(.plain)
                .disabled(licenseManager.storedLicenseKey == nil)

                Button {
                    if let url = URL(string: "https://discord.gg/privatev1") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Label("Official store", systemImage: "cart.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .frame(maxWidth: .infinity).padding(.vertical, 17)
                        .background { PrivateChamferedCard(cut: 22).fill(.ultraThinMaterial) }
                        .background { PrivateChamferedCard(cut: 22).fill(accent.opacity(0.14)) }
                        .clipShape(PrivateChamferedCard(cut: 22))
                        .overlay(PrivateChamferedCard(cut: 22).stroke(Color.white.opacity(0.22), lineWidth: 1))
                        .shadow(color: accent.opacity(0.10), radius: 10, y: 4)
                }
                .buttonStyle(.plain)


            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .onChange(of: selectedProfilePhoto) { item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data),
                   let compressed = image.jpegData(compressionQuality: 0.82) {
                    profilePhotoBase64 = compressed.base64EncodedString()
                    profileImage = image
                }
            }
        }
    }

    private func gameChoice(_ title: String) -> some View {
        Button { selectedGame = title } label: {
            Text(title)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(selectedGame == title
                    ? (isDarkAppearance ? Color.white : Color.black)
                    : Color.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background {
                    PrivateChamferedCard(cut: 10)
                        .fill(selectedGame == title ? accent.opacity(0.72) : Color.white.opacity(0.06))
                }
                .overlay(PrivateChamferedCard(cut: 10).stroke(Color.white.opacity(selectedGame == title ? 0.35 : 0.14), lineWidth: 1))
                .clipShape(PrivateChamferedCard(cut: 10))
        }
        .buttonStyle(.plain)
    }

    private func licenseInfoRow(_ symbol: String, _ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).foregroundStyle(.secondary).frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 13)).foregroundStyle(.secondary)
                Text(value).font(.system(size: 16, weight: .semibold, design: .rounded).monospaced())
            }
            Spacer(minLength: 0)
        }
    }

    private func infoCard(title: String, rows: [(String, String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title).font(.system(size: 13, weight: .bold, design: .rounded)).tracking(2)
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 12) {
                    Image(systemName: row.0).foregroundStyle(.secondary).frame(width: 22)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(row.1).font(.system(size: 13)).foregroundStyle(.secondary)
                        Text(row.2).font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { PrivateChamferedCard(cut: 22).fill(.ultraThinMaterial) }
        .background { PrivateChamferedCard(cut: 22).fill(accent.opacity(0.14)) }
        .clipShape(PrivateChamferedCard(cut: 22))
        .overlay(PrivateChamferedCard(cut: 22).stroke(Color.white.opacity(0.22), lineWidth: 1))
        .shadow(color: accent.opacity(0.10), radius: 10, y: 4)
    }

    private func remainingTime(until date: Date, now: Date) -> String {
        let seconds = max(0, Int(ceil(date.timeIntervalSince(now))))
        let days = seconds / 86_400
        let hours = (seconds % 86_400) / 3_600
        let minutes = (seconds % 3_600) / 60
        let secs = seconds % 60
        return "\(days)d \(String(format: "%02d:%02d:%02d", hours, minutes, secs))"
    }

}

// The two holograms are loaded only from the app bundle, never from user files.
private struct BundledHologramRow: View {
    let filename: String
    let detail: String
    let notify: (String) -> Void
    @State private var active = false
    @State private var busy = false
    @State private var item: PatchLibraryItem?
    @State private var errorMessage: String?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Holograma").font(.system(size: 16, weight: .semibold))
                Text(detail).font(.system(size: 13, weight: .medium)).foregroundStyle(.secondary)
                if let errorMessage {
                    Text(errorMessage).font(.caption).foregroundStyle(.red)
                }
            }
            Spacer(minLength: 8)
            if busy { ProgressView().controlSize(.small) }
            Toggle("Holograma \(detail)", isOn: Binding(
                get: { active },
                set: { changeActive($0) }
            ))
            .labelsHidden()
            .disabled(busy || item == nil)
            .accessibilityLabel("Holograma \(detail)")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 23).stroke(Color.primary.opacity(0.06), lineWidth: 1))
        .shadow(color: .black.opacity(0.055), radius: 11, y: 5)
        .onAppear(perform: load)
    }

    private func load() {
        guard !busy else { return }
        do {
            guard let url = Bundle.main.url(forResource: filename, withExtension: nil, subdirectory: "BundledPatches") else {
                errorMessage = "Archivo integrado no disponible"
                return
            }
            let data = try PatchProjectLibrary.readPackage(at: url)
            let summary = try PatchPackageCodec.inspect(data)
            let decoded = try PatchPackageCodec.decode(data, password: nil)
            item = PatchLibraryItem(summary: summary, project: decoded.project, contentKey: decoded.contentKey, packageURL: url)
            active = DevicePatchService.latestReceipt(projectID: summary.packageID) != nil
            errorMessage = nil
        } catch {
            item = nil
            errorMessage = "No se pudo cargar el holograma"
        }
    }

    private func changeActive(_ value: Bool) {
        guard let item, let project = item.project, !busy else { return }
        busy = true
        errorMessage = nil
        Task {
            do {
                try await Task.detached(priority: .userInitiated) {
                    if value {
                        _ = try DevicePatchService.apply(project: project)
                    } else {
                        guard let receipt = DevicePatchService.latestReceipt(projectID: item.id) else {
                            throw PatchPackageError.restoreFailed
                        }
                        try DevicePatchService.restore(receipt: receipt)
                    }
                }.value
            } catch {
                errorMessage = "No se pudo cambiar el estado del holograma"
            }
            active = DevicePatchService.latestReceipt(projectID: item.id) != nil
            if let errorMessage {
                notify(errorMessage)
            } else if active == value {
                notify(value ? "El patch ha sido activado correctamente" : "El patch ha sido desactivado correctamente")
            } else {
                notify("No se pudo cambiar el estado del holograma")
            }
            busy = false
        }
    }
}


enum WadePalette {
    static let colors: [(name: String, color: Color)] = [
        ("White", .white), ("Black", .black), ("Gray", .gray), ("Red", .red), ("Blue", .blue), ("Green", .green),
        ("Purple", .purple), ("Orange", .orange), ("Pink", .pink), ("Yellow", .yellow),
        ("Cyan", .cyan), ("Turquoise", .teal),
        ("Burgundy", Color(red: 0.55, green: 0.08, blue: 0.12)),
        ("Navy", Color(red: 0.12, green: 0.23, blue: 0.48)),
        ("Lavender", Color(red: 0.65, green: 0.53, blue: 0.85)),
        ("Emerald", Color(red: 0.0, green: 0.55, blue: 0.35)),
        ("Coral", Color(red: 0.98, green: 0.38, blue: 0.34)),
        ("Gold", Color(red: 0.76, green: 0.58, blue: 0.16))
    ]
}


private struct AnimatedGIFBanner: UIViewRepresentable {
    let name: String

    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.accessibilityIdentifier = name
        imageView.image = Self.loadAnimatedGIF(named: name)
        return imageView
    }

    func updateUIView(_ imageView: UIImageView, context: Context) {
        guard imageView.accessibilityIdentifier != name else { return }
        imageView.accessibilityIdentifier = name
        imageView.image = Self.loadAnimatedGIF(named: name)
    }

    private static func loadAnimatedGIF(named name: String) -> UIImage? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "gif"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return nil
        }

        let frameCount = CGImageSourceGetCount(source)
        guard frameCount > 1 else {
            guard let frame = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
            return UIImage(cgImage: frame)
        }

        var frames: [UIImage] = []
        var totalDuration: TimeInterval = 0

        for index in 0..<frameCount {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil) else { continue }
            let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any]
            let gifProperties = properties?[kCGImagePropertyGIFDictionary] as? [CFString: Any]
            let unclampedDelay = gifProperties?[kCGImagePropertyGIFUnclampedDelayTime] as? NSNumber
            let clampedDelay = gifProperties?[kCGImagePropertyGIFDelayTime] as? NSNumber
            let delay = max(0.02, unclampedDelay?.doubleValue ?? clampedDelay?.doubleValue ?? 0.1)
            totalDuration += delay
            frames.append(UIImage(cgImage: cgImage))
        }

        guard !frames.isEmpty else { return nil }
        return UIImage.animatedImage(with: frames, duration: max(totalDuration, 0.1))
    }
}
