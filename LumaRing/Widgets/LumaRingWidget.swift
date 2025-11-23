import WidgetKit
import SwiftUI

struct LumaRingEntry: TimelineEntry {
    let date: Date
    let brightness: Double
    let effect: String
    let palette: [Color]
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> LumaRingEntry {
        LumaRingEntry(date: .init(), brightness: 0.6, effect: "Aurora", palette: Palette.aurora.colors.compactMap { Color(hex: $0) })
    }

    func getSnapshot(in context: Context, completion: @escaping (LumaRingEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LumaRingEntry>) -> Void) {
        let entry = LumaRingEntry(date: .init(), brightness: 0.6, effect: "Aurora", palette: Palette.aurora.colors.compactMap { Color(hex: $0) })
        completion(Timeline(entries: [entry], policy: .atEnd))
    }
}

struct LumaRingWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack {
            RingPreviewView(ledColors: MockStream.generateLEDs(palette: entry.palette), size: 120, interaction: .constant(false), onTapLED: { _ in }, onPaint: { _,_ in }, onRotate: {_ in}, onPinch: {_ in})
            Text(entry.effect)
                .font(.caption)
        }
        .padding()
        .background(MeshBackground(palette: entry.palette, brightness: entry.brightness))
    }
}

struct LumaRingWidget: Widget {
    let kind: String = "LumaRingWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            LumaRingWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("LumaRing")
        .description("Control your lamp at a glance")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
