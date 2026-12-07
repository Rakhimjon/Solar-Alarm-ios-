//
//  FocusTimerView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  "Qumsoat": hourglass, thin big time, text presets, one pill button.
//  Layout, sizes and colors follow the Flutter app.
//

import FamilyControls
import SwiftUI

struct FocusTimerView: View {
    @State private var viewModel: FocusTimerViewModel
    @State private var isPickingDuration = false
    @State private var isPickingApps = false

    init(viewModel: FocusTimerViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                taskRow
                    .frame(height: 24)
                    .padding(.bottom, AppSpacing.s8)
                // Only the hourglass redraws at 30 fps; the rest of the screen does not.
                TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !viewModel.isRunning)) { context in
                    Hourglass(progress: viewModel.progress(at: context.date), isRunning: viewModel.isRunning, time: context.date)
                }
                .frame(width: 170, height: 170)
                .accessibilityHidden(true)
                .padding(.bottom, AppSpacing.s20)
                // Each second while running; each minute when stopped, which
                // keeps the prayer warning current.
                TimelineView(.periodic(from: .now, by: viewModel.isRunning ? 1 : 60)) { context in
                    VStack(spacing: 0) {
                        Text(format(viewModel.remaining(at: context.date)))
                            .font(.appHero)
                            .tracking(1)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .foregroundStyle(Color.solarTextPrimary)
                            .contentTransition(.numericText(countsDown: true))
                            .accessibilityIdentifier("focus_time")
                            .accessibilityLabel("Qolgan vaqt \(format(viewModel.remaining(at: context.date)))")
                            // Tap the time to set a custom duration (only when idle).
                            .onTapGesture { if viewModel.status == .idle { isPickingDuration = true } }
                            .accessibilityAddTraits(viewModel.status == .idle ? .isButton : [])
                            .accessibilityHint(viewModel.status == .idle ? "Vaqtni o'zgartirish" : "")
                        Text(statusText(at: context.date))
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(isHighlighted(at: context.date) ? Color.solarPrimary : Color.solarTextMuted)
                    }
                    .onChange(of: Int(context.date.timeIntervalSince1970)) { viewModel.tick(context.date) }
                }
                .padding(.bottom, AppSpacing.s24)
                presets
                    .padding(.bottom, AppSpacing.s12)
                deepWorkRow
                    .padding(.bottom, AppSpacing.s12)
                keepScreenOnRow
                    .padding(.bottom, AppSpacing.s12)
                rhythmRow
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s4)
            .padding(.bottom, AppSpacing.s24)
        }
        .scrollBounceBehavior(.basedOnSize)
        // Pinned, so the toggles never push Start off screen.
        .safeAreaInset(edge: .bottom) {
            controls
                .padding(.vertical, AppSpacing.s12)
                .frame(maxWidth: .infinity)
                .background(Color.solarBackground)
        }
        .background(Color.solarBackground)
        .navigationTitle("Qumsoat Fokus")
        .sheet(isPresented: $isPickingDuration) {
            DurationPicker(minutes: viewModel.selectedMinutes) { viewModel.didSelectPreset($0) }
        }
        .sensoryFeedback(.success, trigger: viewModel.status == .completed) { _, new in new }
    }

    private func statusText(at now: Date) -> String {
        if let prayer = viewModel.prayerPause {
            return "🕌 \(prayer.title) vaqti. Namozdan so'ng davom eting"
        }
        if let prayer = viewModel.upcomingPrayer(at: now) {
            return "\(prayer.event.title) \(prayer.date.formatted(date: .omitted, time: .shortened)) da fokus pauza bo'ladi"
        }
        switch (viewModel.status, viewModel.phase) {
        case (.completed, .rest): return "Tanaffus tugadi. Yana fokusmi?"
        case (.completed, .focus): return "Fokus vaqti tugadi 🎉"
        case (.running, .rest): return "☕ Tanaffus. Turing, suv iching"
        case (.running, .focus): return viewModel.isLocked ? "🔒 Deep Work" : "Fokusda bo'ling"
        case (.paused, _): return "Pauza"
        case (.idle, _): return "Vaqtni o'zgartirish uchun bosing"
        }
    }

    private func isHighlighted(at now: Date) -> Bool {
        viewModel.isLocked || viewModel.prayerPause != nil || viewModel.phase == .rest || viewModel.upcomingPrayer(at: now) != nil
    }

    /// Attached plan: plain muted text, ✕ detaches it.
    @ViewBuilder
    private var taskRow: some View {
        if let task = viewModel.task {
            HStack(spacing: 6) {
                Text(task.title)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Color.solarTextMuted)
                    .lineLimit(1)
                if !viewModel.isRunning {
                    Button("Ajratish", systemImage: "xmark.circle.fill", action: viewModel.didTapDetachTask)
                        .labelStyle(.iconOnly)
                        .font(.system(size: 16))
                        .foregroundStyle(Color.solarCardBorder)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
            }
            .accessibilityIdentifier("focus_task_chip")
        }
    }

    /// Presets as plain text; the selected one is bold amber.
    private var presets: some View {
        HStack(spacing: 0) {
            ForEach(FocusTimerModel.presets, id: \.self) { minutes in
                let isSelected = viewModel.selectedMinutes == minutes
                Button { viewModel.didSelectPreset(minutes) } label: {
                    Text("\(minutes) daq")
                        .font(.system(.subheadline, weight: isSelected ? .bold : .regular))
                        .foregroundStyle(isSelected ? Color.solarPrimary : Color.solarTextMuted)
                        .padding(.horizontal, AppSpacing.s12)
                        .frame(minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isRunning)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("focus_preset_\(minutes)")
            }
        }
        .sensoryFeedback(.selection, trigger: viewModel.selectedMinutes)
    }

    /// Toggle plus app picker; the picked apps are shielded while running.
    private var deepWorkRow: some View {
        VStack(spacing: 0) {
            Toggle(isOn: Binding(
                get: { viewModel.isDeepWorkEnabled },
                set: { isOn in Task { await viewModel.didToggleDeepWork(isOn) } }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Qat'iy rejim (Deep Work)")
                        .font(.system(.subheadline, weight: .medium))
                        .foregroundStyle(Color.solarTextPrimary)
                    Text("Tanlangan ilovalarni to'sish")
                        .font(.caption)
                        .foregroundStyle(Color.solarTextMuted)
                }
            }
            .tint(Color.solarPrimary)
            .padding(.vertical, 10)
            .accessibilityIdentifier("focus_deep_work")
            if viewModel.isDeepWorkEnabled {
                Divider().overlay(Color.solarCardBorder)
                Button { isPickingApps = true } label: {
                    HStack {
                        Text("Ilovalarni tanlash")
                            .font(.subheadline)
                            .foregroundStyle(Color.solarTextPrimary)
                        Spacer()
                        Text(viewModel.blockedCount == 0 ? "Tanlanmagan" : "\(viewModel.blockedCount) ta")
                            .font(.subheadline)
                            .foregroundStyle(viewModel.blockedCount == 0 ? Color.solarPrimary : Color.solarTextMuted)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.solarTextMuted)
                    }
                    .frame(minHeight: 44)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("focus_pick_apps")
            }
        }
        .disabled(viewModel.isRunning)
        .padding(.leading, AppSpacing.s16)
        .padding(.trailing, AppSpacing.s12)
        .background(Color.solarCard, in: .rect(cornerRadius: AppSpacing.cardRadius))
        .familyActivityPicker(isPresented: $isPickingApps, selection: $viewModel.blockedApps)
    }

    private var keepScreenOnRow: some View {
        Toggle(isOn: $viewModel.keepsScreenOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Ekranni yoniq saqlash")
                    .font(.system(.subheadline, weight: .medium))
                    .foregroundStyle(Color.solarTextPrimary)
                Text("Fokus vaqtida ekran o'chmaydi")
                    .font(.caption)
                    .foregroundStyle(Color.solarTextMuted)
            }
        }
        .tint(Color.solarPrimary)
        .disabled(viewModel.isRunning)
        .padding(.leading, AppSpacing.s16)
        .padding(.trailing, AppSpacing.s12)
        .padding(.vertical, 10)
        .background(Color.solarCard, in: .rect(cornerRadius: AppSpacing.cardRadius))
    }

    /// Pomodoro breaks and the prayer pause.
    private var rhythmRow: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $viewModel.startsBreaks) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Avto tanaffus")
                        .font(.system(.subheadline, weight: .medium))
                        .foregroundStyle(Color.solarTextPrimary)
                    Text("Har fokusdan so'ng \(viewModel.shortBreakMinutes) daq, har \(FocusTimerModel.sessionsPerLongBreak)-sidan so'ng \(viewModel.longBreakMinutes) daq")
                        .font(.caption)
                        .foregroundStyle(Color.solarTextMuted)
                }
            }
            .padding(.vertical, 10)
            .accessibilityIdentifier("focus_breaks")
            if viewModel.startsBreaks {
                Divider().overlay(Color.solarCardBorder)
                breakPicker("Qisqa tanaffus", selection: $viewModel.shortBreakMinutes, choices: FocusTimerModel.shortBreakChoices)
                    .accessibilityIdentifier("focus_short_break")
                Divider().overlay(Color.solarCardBorder)
                breakPicker("Uzun tanaffus", selection: $viewModel.longBreakMinutes, choices: FocusTimerModel.longBreakChoices)
                    .accessibilityIdentifier("focus_long_break")
            }
            Divider().overlay(Color.solarCardBorder)
            Toggle(isOn: $viewModel.pausesForPrayer) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Namoz vaqtida pauza")
                        .font(.system(.subheadline, weight: .medium))
                        .foregroundStyle(Color.solarTextPrimary)
                    Text("Namoz kirganda fokus to'xtaydi, ilovalar ochiladi")
                        .font(.caption)
                        .foregroundStyle(Color.solarTextMuted)
                }
            }
            .padding(.vertical, 10)
            .accessibilityIdentifier("focus_prayer_pause")
        }
        .tint(Color.solarPrimary)
        .disabled(viewModel.isRunning)
        .padding(.leading, AppSpacing.s16)
        .padding(.trailing, AppSpacing.s12)
        .background(Color.solarCard, in: .rect(cornerRadius: AppSpacing.cardRadius))
    }

    /// One break length as a menu of minute choices.
    private func breakPicker(_ title: String, selection: Binding<Int>, choices: [Int]) -> some View {
        Picker(selection: selection) {
            ForEach(choices, id: \.self) { Text("\($0) daq").tag($0) }
        } label: {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(Color.solarTextPrimary)
        }
        .pickerStyle(.menu)
        .frame(minHeight: 44)
    }

    private var controls: some View {
        HStack(spacing: AppSpacing.s12) {
            if viewModel.status != .idle {
                Button("Qayta", systemImage: "arrow.counterclockwise", action: viewModel.didTapReset)
                    .labelStyle(.iconOnly)
                    .font(.system(size: 22))
                    .foregroundStyle(Color.solarTextMuted)
                    .frame(width: 52, height: 52)
                    .contentShape(.rect)
                    .accessibilityIdentifier("focus_reset")
            }
            if viewModel.isRunning && viewModel.phase == .rest {
                Button {
                    Task { await viewModel.didTapSkipBreak() }
                } label: {
                    pill("O'tkazish", symbol: "forward.fill", filled: true)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("focus_skip_break")
            } else if viewModel.isRunning {
                Button(action: viewModel.didTapPause) {
                    pill("Pauza", symbol: "pause.fill", filled: true)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("focus_pause")
            } else {
                Button {
                    if viewModel.status == .completed { viewModel.didTapReset() }
                    Task { await viewModel.didTapStart() }
                } label: {
                    pill(startTitle, symbol: "play.fill", filled: false)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("focus_start")
            }
            if viewModel.status != .idle {
                // Balances the reset button so the pill stays centered.
                Color.clear.frame(width: 52, height: 52)
            }
        }
    }

    private var startTitle: String {
        switch viewModel.status {
        case .completed: viewModel.phase == .rest ? "Fokusni boshlash" : "Yana boshlash"
        case .paused: "Davom etish"
        default: "Boshlash"
        }
    }

    /// Tinted amber pill (idle) or plain card pill (running), as in Flutter.
    private func pill(_ title: String, symbol: String, filled: Bool) -> some View {
        Label(title, systemImage: symbol)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(filled ? Color.solarTextPrimary : Color.solarPrimary)
            .padding(.horizontal, 40)
            .frame(minHeight: 50)
            .background(filled ? Color.solarCard : Color.solarPrimary.opacity(0.14), in: .capsule)
            .overlay { Capsule().strokeBorder(filled ? .clear : Color.solarPrimary.opacity(0.45)) }
            .contentShape(.capsule)
    }

    private func format(_ seconds: TimeInterval) -> String {
        let s = Int(seconds.rounded(.up))
        return String(format: "%02d:%02d", s / 60, s % 60)
    }
}

/// Hours and minutes wheels in a short sheet (Flutter CupertinoTimerPicker).
private struct DurationPicker: View {
    let onDone: (Int) -> Void
    @State private var hours: Int
    @State private var minutes: Int
    @Environment(\.dismiss) private var dismiss

    init(minutes total: Int, onDone: @escaping (Int) -> Void) {
        self.onDone = onDone
        _hours = State(initialValue: total / 60)
        _minutes = State(initialValue: total % 60)
    }

    var body: some View {
        NavigationStack {
            HStack(spacing: 0) {
                Picker("Soat", selection: $hours) {
                    ForEach(0..<24, id: \.self) { Text("\($0) soat") }
                }
                Picker("Daqiqa", selection: $minutes) {
                    ForEach(0..<60, id: \.self) { Text("\($0) daq") }
                }
            }
            .pickerStyle(.wheel)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Bekor") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Tayyor") {
                        onDone(hours * 60 + minutes)
                        dismiss()
                    }
                    // The timer works in whole minutes; at least 1.
                    .disabled(hours * 60 + minutes == 0)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(Color.solarPrimary)
        .presentationDetents([.height(300)])
    }
}

/// Glass hourglass with gradient sand, a funnel on top, a dune below and
/// animated grains in the stream. Port of the Flutter `HourglassWidget`.
private struct Hourglass: View {
    let progress: Double
    let isRunning: Bool
    let time: Date
    @Environment(\.colorScheme) private var colorScheme

    private static let topSand = Gradient(colors: [rgb(0xFFE082), rgb(0xFFCA28), rgb(0xFFB300)])
    private static let bottomSand = Gradient(colors: [rgb(0xFFD54F), rgb(0xFFCA28), rgb(0xFFA000)])

    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            let cx = w / 2, cy = h / 2
            let isDark = colorScheme == .dark
            let p = min(1, max(0, progress))

            // Stand plates.
            for y in [h * 0.065, h * 0.90] {
                let plate = Path(roundedRect: CGRect(x: w * 0.15, y: y, width: w * 0.70, height: h * 0.035), cornerRadius: 5)
                context.fill(plate, with: .color(isDark ? rgb(0x263244) : rgb(0xCBD5E1)))
                context.stroke(plate, with: .color(isDark ? rgb(0x334155) : rgb(0xE2E8F0)), lineWidth: 1.2)
            }

            let glass = glassPath(w: w, h: h, cx: cx, cy: cy)
            let peakY = bottomPeakY(h: h, cy: cy, p: p)

            context.drawLayer { layer in
                layer.clip(to: glass)
                layer.fill(Path(CGRect(origin: .zero, size: size)), with: .color(isDark ? .white.opacity(0.02) : .black.opacity(0.02)))
                drawTopSand(layer, w: w, h: h, cx: cx, cy: cy, p: p)
                drawBottomSand(layer, w: w, h: h, cx: cx, cy: cy, p: p, peakY: peakY)
                if isRunning && p > 0 && p < 0.995 {
                    drawStream(layer, cx: cx, cy: cy, peakY: peakY)
                }
            }

            context.stroke(glass, with: .color(isDark ? .white.opacity(0.25) : .black.opacity(0.2)), style: StrokeStyle(lineWidth: 3, lineCap: .round))

            // Specular streaks on the left side of both bulbs.
            var shine = Path()
            shine.move(to: CGPoint(x: w * 0.26, y: h * 0.14))
            shine.addCurve(to: CGPoint(x: cx - 12, y: cy - 10), control1: CGPoint(x: w * 0.26, y: cy * 0.60), control2: CGPoint(x: cx - 14, y: cy - 14))
            shine.move(to: CGPoint(x: cx - 12, y: cy + 10))
            shine.addCurve(to: CGPoint(x: w * 0.26, y: h * 0.86), control1: CGPoint(x: cx - 14, y: cy + 14), control2: CGPoint(x: w * 0.26, y: h - cy * 0.60))
            context.stroke(shine, with: .color(.white.opacity(isDark ? 0.22 : 0.35)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
    }

    private func glassPath(w: CGFloat, h: CGFloat, cx: CGFloat, cy: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: w * 0.22, y: h * 0.10))
        path.addCurve(to: CGPoint(x: cx - 7, y: cy), control1: CGPoint(x: w * 0.23, y: cy * 0.65), control2: CGPoint(x: cx - 11, y: cy - 8))
        path.addCurve(to: CGPoint(x: w * 0.22, y: h * 0.90), control1: CGPoint(x: cx - 11, y: cy + 8), control2: CGPoint(x: w * 0.23, y: h - cy * 0.65))
        path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.90))
        path.addCurve(to: CGPoint(x: cx + 7, y: cy), control1: CGPoint(x: w * 0.77, y: h - cy * 0.65), control2: CGPoint(x: cx + 11, y: cy + 8))
        path.addCurve(to: CGPoint(x: w * 0.78, y: h * 0.10), control1: CGPoint(x: cx + 11, y: cy - 8), control2: CGPoint(x: w * 0.77, y: cy * 0.65))
        path.closeSubpath()
        return path
    }

    private func bottomPeakY(h: CGFloat, cy: CGFloat, p: Double) -> CGFloat {
        guard p > 0.002 else { return h * 0.895 }
        let baseY = h * 0.895 - (h * 0.895 - (cy + 14)) * p
        let rise = (isRunning ? 16.0 : 8.0) * (1 - p * 0.4)
        return min(h * 0.895, max(cy + 12, baseY - rise))
    }

    private func drawTopSand(_ context: GraphicsContext, w: CGFloat, h: CGFloat, cx: CGFloat, cy: CGFloat, p: Double) {
        let remaining = 1 - p
        guard remaining > 0.005 else { return }
        let surface = cy - (cy - h * 0.12) * remaining
        let funnel = isRunning && remaining > 0.05 ? min(12, max(3, 14 * remaining)) : 4 * remaining

        var sand = Path()
        sand.move(to: CGPoint(x: w * 0.10, y: cy))
        sand.addLine(to: CGPoint(x: w * 0.10, y: surface))
        sand.addQuadCurve(to: CGPoint(x: w * 0.90, y: surface), control: CGPoint(x: cx, y: surface + funnel))
        sand.addLine(to: CGPoint(x: w * 0.90, y: cy))
        sand.closeSubpath()
        context.fill(sand, with: .linearGradient(Self.topSand, startPoint: CGPoint(x: cx, y: surface), endPoint: CGPoint(x: cx, y: cy)))

        var rim = Path()
        rim.move(to: CGPoint(x: w * 0.15, y: surface))
        rim.addQuadCurve(to: CGPoint(x: w * 0.85, y: surface), control: CGPoint(x: cx, y: surface + funnel))
        context.stroke(rim, with: .color(rgb(0xFF8F00).opacity(0.35)), lineWidth: 1.5)
    }

    private func drawBottomSand(_ context: GraphicsContext, w: CGFloat, h: CGFloat, cx: CGFloat, cy: CGFloat, p: Double, peakY: CGFloat) {
        guard p > 0.002 else { return }
        let baseY = h * 0.895 - (h * 0.895 - (cy + 14)) * p

        var dune = Path()
        dune.move(to: CGPoint(x: w * 0.10, y: h * 0.92))
        dune.addLine(to: CGPoint(x: w * 0.10, y: baseY))
        dune.addCurve(to: CGPoint(x: cx, y: peakY), control1: CGPoint(x: cx - 18, y: baseY - 2), control2: CGPoint(x: cx - 8, y: peakY))
        dune.addCurve(to: CGPoint(x: w * 0.90, y: baseY), control1: CGPoint(x: cx + 8, y: peakY), control2: CGPoint(x: cx + 18, y: baseY - 2))
        dune.addLine(to: CGPoint(x: w * 0.90, y: h * 0.92))
        dune.closeSubpath()
        context.fill(dune, with: .linearGradient(Self.bottomSand, startPoint: CGPoint(x: cx, y: peakY), endPoint: CGPoint(x: cx, y: h * 0.90)))

        var ridge = Path()
        ridge.move(to: CGPoint(x: cx - 12, y: peakY + 3))
        ridge.addQuadCurve(to: CGPoint(x: cx + 12, y: peakY + 3), control: CGPoint(x: cx, y: peakY))
        context.stroke(ridge, with: .color(rgb(0xFFE082).opacity(0.6)), lineWidth: 1.5)
    }

    private func drawStream(_ context: GraphicsContext, cx: CGFloat, cy: CGFloat, peakY: CGFloat) {
        let length = min(200, max(0, peakY - cy))
        guard length >= 2 else { return }
        // 0...1 loop every 0.9 s, like the Flutter AnimationController.
        let anim = time.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 0.9) / 0.9

        var stream = Path()
        stream.move(to: CGPoint(x: cx, y: cy))
        stream.addLine(to: CGPoint(x: cx, y: peakY))
        context.stroke(stream, with: .linearGradient(Self.topSand, startPoint: CGPoint(x: cx, y: cy), endPoint: CGPoint(x: cx, y: peakY)), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))

        // Grains speeding up as they fall.
        for i in 0..<16 {
            let t = (anim + Double(i) * 0.0625).truncatingRemainder(dividingBy: 1)
            let y = cy + length * pow(t, 1.4)
            let x = cx + sin(Double(i) * 4.3 + anim * 22) * 1.3
            let isAccent = i % 3 == 0
            let r: CGFloat = isAccent ? 1.5 : 1.1
            context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(isAccent ? rgb(0xFFF9C4) : rgb(0xFFCA28)))
        }

        // Splash where the stream hits the dune.
        for i in 0..<8 {
            let t = (anim * 1.8 + Double(i) * 0.125).truncatingRemainder(dividingBy: 1)
            let direction: Double = i.isMultiple(of: 2) ? 1 : -1
            let angle = 0.25 + Double(i % 4) * 0.22
            let distance = t * 12
            let x = cx + direction * cos(angle) * distance
            let y = peakY - sin(angle) * distance * 0.6 + t * t * 4.5
            let alpha = min(1, max(0, (1 - t) * 0.85))
            context.fill(Path(ellipseIn: CGRect(x: x - 1.2, y: y - 1.2, width: 2.4, height: 2.4)), with: .color(rgb(0xFFE082).opacity(alpha)))
        }
    }
}

private func rgb(_ hex: UInt32) -> Color {
    Color(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
}

#Preview {
    NavigationStack {
        FocusTimerView(viewModel: AppContainer.preview.focusTimer)
    }
}
