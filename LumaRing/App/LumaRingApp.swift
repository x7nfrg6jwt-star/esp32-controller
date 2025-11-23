import SwiftUI
import ActivityKit

@main
struct LumaRingApp: App {
    @StateObject private var lampViewModel = LampViewModel()
    @StateObject private var effectsViewModel = EffectsViewModel()
    @StateObject private var scenesViewModel = ScenesViewModel()
    @StateObject private var deviceViewModel = DeviceViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(lampViewModel)
                .environmentObject(effectsViewModel)
                .environmentObject(scenesViewModel)
                .environmentObject(deviceViewModel)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var lampViewModel: LampViewModel
    @EnvironmentObject private var effectsViewModel: EffectsViewModel
    @EnvironmentObject private var scenesViewModel: ScenesViewModel
    @EnvironmentObject private var deviceViewModel: DeviceViewModel
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack {
            MeshBackground(palette: lampViewModel.state.paletteColors(), brightness: lampViewModel.state.brightness)
                .ignoresSafeArea()

            TabView(selection: $selectedTab) {
                ControlView()
                    .tabItem { Label("Control", systemImage: "slider.horizontal.3") }
                    .tag(0)
                EffectsView()
                    .tabItem { Label("Effects", systemImage: "sparkles") }
                    .tag(1)
                ScenesView()
                    .tabItem { Label("Scenes", systemImage: "square.grid.3x3") }
                    .tag(2)
            }
            .tint(lampViewModel.accentColor)

            if lampViewModel.showNowPlayingBar {
                NowPlayingBarView(effect: effectsViewModel.currentEffectDefinition(), progress: lampViewModel.effectProgress, speed: lampViewModel.effectSpeed) {
                    lampViewModel.nextEffect(from: effectsViewModel)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .environmentObject(lampViewModel)
            }
        }
        .sheet(isPresented: $deviceViewModel.showDeviceSheet) {
            DeviceSheetView()
                .environmentObject(deviceViewModel)
        }
        .onAppear {
            lampViewModel.bind(effects: effectsViewModel, scenes: scenesViewModel, device: deviceViewModel)
            lampViewModel.startMockStream()
        }
    }
}
