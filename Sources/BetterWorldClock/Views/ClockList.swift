import SwiftUI

/// The rows shared by the Dynamic Island panel and the menu bar panel.
struct ClockList: View {
    @ObservedObject var store: Store
    let now: Date
    var islandStyle: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let clocks = Clock.visible(store.cities, at: now)
        let sun = clocks.map { $0.nextSunEvent(after: now) }
        let night = sun.map(\.isNight)
        // Columns are as wide as the widest value shown in any row, so values line up without big gaps.
        let columns = DetailColumns(
            temperatures: clocks.compactMap { store.weather[$0.id] }.map { store.unit.format($0.temperature) },
            countdowns: sun.compactMap { $0.countdown(from: now) },
            polarLabels: sun.compactMap(\.polarLabel)
        )
        if islandStyle {
            VStack(spacing: 7) {
                ForEach(Array(clocks.enumerated()), id: \.element.id) { index, clock in
                    let isNight = night[index]
                    let cardShape = RoundedRectangle(cornerRadius: 16, style: .continuous)
                    ClockRow(clock: clock, now: now, weather: store.weather[clock.id], sun: sun[index], options: store.display,
                             columns: columns, islandStyle: true)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 3)
                        .background {
                            cardShape
                                .fill(isNight
                                    ? Color(red: 0.051, green: 0.110, blue: 0.176)   // #0d1c2d
                                    : Color(red: 0.008, green: 0.059, blue: 0.122))  // #010f1f
                                .overlay {
                                    cardShape.stroke(Color.white.opacity(0.06), lineWidth: 0.75)
                                }
                        }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(Array(clocks.enumerated()), id: \.element.id) { index, clock in
                    let nightAbove = index > 0 && night[index - 1]
                    let nightBelow = index < clocks.count - 1 && night[index + 1]
                    ClockRow(clock: clock, now: now, weather: store.weather[clock.id], sun: sun[index], options: store.display,
                             columns: columns, islandStyle: false)
                        .background {
                            // Neighbouring night rows join into one band, so the dark side of the world reads at a glance.
                            if night[index] {
                                UnevenRoundedRectangle(
                                    topLeadingRadius: nightAbove ? 0 : 12,
                                    bottomLeadingRadius: nightBelow ? 0 : 12,
                                    bottomTrailingRadius: nightBelow ? 0 : 12,
                                    topTrailingRadius: nightAbove ? 0 : 12,
                                    style: .continuous
                                )
                                .fill(Color.black.opacity(colorScheme == .dark ? 0.35 : 0.14))
                                .padding(.horizontal, -10)
                            }
                        }
                        .overlay(alignment: .top) {
                            // No divider where a night band starts or ends; its edge already separates the rows.
                            if index > 0, night[index] == night[index - 1] {
                                Divider()
                            }
                        }
                }
                Color.clear.frame(width: 284, height: 0)  // minimum width; the list grows to fit long names
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
        }
    }
}
