import SwiftUI
import WidgetKit
import UIKit

struct WaterEntry: TimelineEntry {
    let date: Date
    var image: UIImage?
    var amount = "HydroSen"
    var add = "+1"
}

struct WaterProvider: TimelineProvider {
    func placeholder(in context: Context) -> WaterEntry { WaterEntry(date: Date()) }

    private func entry(_ date: Date, _ family: WidgetFamily) -> WaterEntry {
        guard let url = WidgetStore.snapshot,
              let bytes = try? Data(contentsOf: url),
              let payload = try? PropertyListSerialization.propertyList(from: bytes, format: nil) as? [String: Any]
        else { return WaterEntry(date: date) }
        let parts = Calendar(identifier: .gregorian).dateComponents([.year,.month,.day], from: date)
        let day = (parts.year ?? 0)*10000 + (parts.month ?? 0)*100 + (parts.day ?? 0)
        let fresh = (payload["day"] as? Int) == day
        let key = (fresh ? "" : "empty") + (family == .systemMedium ? "wide" : "small")
        var item = WaterEntry(date: date)
        if let png = payload[key] as? Data { item.image = UIImage(data: png) }
        item.amount = payload[fresh ? "amount" : "emptyAmount"] as? String ?? "HydroSen"
        item.add = payload["add"] as? String ?? "+1"
        return item
    }

    func getSnapshot(in context: Context, completion: @escaping (WaterEntry) -> Void) {
        completion(entry(Date(), context.family))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WaterEntry>) -> Void) {
        let now = Date()
        let midnight = Calendar.current.startOfDay(for: now).addingTimeInterval(1)
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: midnight)!
        completion(Timeline(entries: [entry(now, context.family), entry(tomorrow, context.family)], policy: .atEnd))
    }
}

struct WaterView: View {
    @Environment(\.widgetFamily) private var family
    let item: WaterEntry
    var body: some View {
        GeometryReader { bounds in
            if let image = item.image {
                Image(uiImage: image).resizable()
                    .frame(width: bounds.size.width, height: bounds.size.height)
                    .accessibilityLabel(Text(item.amount))
                if family == .systemMedium {
                    Button(intent: AddGlass()) {
                        Color.white.opacity(0.001)
                            .frame(width: bounds.size.width * 0.62, height: bounds.size.height * 0.32)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(item.add))
                    .position(x: bounds.size.width * 0.65, y: bounds.size.height * 0.78)
                }
            } else {
                Label("HydroSen", systemImage: "drop.fill").foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }.containerBackground(for: .widget) { Color(red: 0.06, green: 0.14, blue: 0.22) }
    }
}

@main
struct HydroWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "HydroWidget", provider: WaterProvider()) { item in
            WaterView(item: item)
        }
        .configurationDisplayName("HydroSen")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}
