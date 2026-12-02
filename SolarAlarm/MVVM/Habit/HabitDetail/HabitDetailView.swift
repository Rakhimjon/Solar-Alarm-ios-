//
//  HabitDetailView.swift
//  SolarAlarm
//
//  Created by Rakhim Abdullayev on 30.11.2026.
//
//  One habit: streak stats, the whole year as a grid, and a month calendar
//  for ticking past days.
//

import SwiftUI

struct HabitDetailView: View {
    @State private var viewModel: HabitDetailViewModel

    init(viewModel: HabitDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            if let habit = viewModel.habit, let stats = viewModel.stats {
                VStack(spacing: AppSpacing.s16) {
                    header(habit)
                    statsGrid(stats)
                    yearCard(habit)
                    monthCard(habit)
                    if !viewModel.notes.isEmpty {
                        notesCard(tint: habit.color.color)
                    }
                }
                .padding(.horizontal, AppSpacing.s16)
                .padding(.bottom, AppSpacing.s24)
            }
        }
        .background(Color.solarBackground)
        .navigationTitle(viewModel.habit?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Ko'proq", systemImage: "ellipsis") {
                    Button("Tahrirlash", systemImage: "pencil") { viewModel.isEditing = true }
                    Button("Bugungi izoh", systemImage: "note.text") { viewModel.didTapNote(.now) }
                    if viewModel.habit?.isArchived == true {
                        Button("Arxivdan chiqarish", systemImage: "tray.and.arrow.up", action: viewModel.didToggleArchive)
                    } else {
                        Button("Arxivlash", systemImage: "archivebox", action: viewModel.didToggleArchive)
                    }
                    Button("O'chirish", systemImage: "trash", role: .destructive) { viewModel.isConfirmingDelete = true }
                }
            }
        }
        .sheet(isPresented: $viewModel.isEditing) {
            HabitFormView(viewModel: viewModel.formViewModel())
        }
        .confirmationDialog("Odat va uning tarixi o'chiriladi.", isPresented: $viewModel.isConfirmingDelete, titleVisibility: .visible) {
            Button("O'chirish", role: .destructive, action: viewModel.didConfirmDelete)
        }
        .alert(
            viewModel.noteDay?.formatted(.dateTime.day().month(.wide)) ?? "",
            isPresented: Binding(get: { viewModel.noteDay != nil }, set: { if !$0 { viewModel.noteDay = nil } })
        ) {
            TextField("Izoh", text: $viewModel.noteText)
            Button("Saqlash", action: viewModel.didSaveNote)
            Button("Bekor", role: .cancel) {}
        } message: {
            Text("Shu kun haqida qisqa izoh. Bo'sh qoldirsangiz, izoh o'chadi.")
        }
        .onAppear { viewModel.load() }
    }

    private func header(_ habit: Habit) -> some View {
        HStack(spacing: AppSpacing.s16) {
            Image(systemName: habit.icon)
                .font(.title)
                .foregroundStyle(habit.color.color)
                .frame(width: 60, height: 60)
                .background(habit.color.color.opacity(0.15), in: .rect(cornerRadius: 16))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: AppSpacing.s4) {
                Text(habit.name)
                    .font(.appTitle)
                    .foregroundStyle(Color.solarTextPrimary)
                Text(habit.dailyTarget > 1 ? "\(habit.scheduleText) · bugun \(habit.count(on: .now))/\(habit.dailyTarget)" : habit.scheduleText)
                    .font(.appCaption)
                    .foregroundStyle(Color.solarTextMuted)
            }
            Spacer()
        }
        .padding(.top, AppSpacing.s8)
    }

    private func statsGrid(_ stats: HabitDetailModel.Stats) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: AppSpacing.s12), GridItem(.flexible())], spacing: AppSpacing.s12) {
            tile("Joriy seriya", "\(stats.current)")
            tile("Eng uzun", "\(stats.best)")
            tile("Odat kuchi", "\(Int((stats.strength * 100).rounded()))%")
            tile("30 kunlik", "\(Int((stats.rate * 100).rounded()))%")
        }
    }

    private func tile(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s4) {
            Text(value)
                .font(.system(.title, weight: .light).monospacedDigit())
                .foregroundStyle(Color.solarTextPrimary)
            Text(title)
                .font(.appCaption)
                .foregroundStyle(Color.solarTextMuted)
        }
        .solarCard()
        .accessibilityElement(children: .combine)
    }

    private func yearCard(_ habit: Habit) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s12) {
            Text("So'nggi yil")
                .font(.appHeadline)
                .foregroundStyle(Color.solarTextPrimary)
            ScrollView(.horizontal, showsIndicators: false) {
                HabitGrid(habit: habit, weeks: 53, cell: 14)
            }
            .defaultScrollAnchor(.trailing)
        }
        .solarCard()
    }

    private func monthCard(_ habit: Habit) -> some View {
        let tint = habit.color.color
        return VStack(spacing: AppSpacing.s12) {
            HStack {
                Button("Oldingi oy", systemImage: "chevron.left") { viewModel.didChangeMonth(by: -1) }
                    .labelStyle(.iconOnly)
                    .frame(width: 44, height: 44)
                Spacer()
                Text(viewModel.month, format: .dateTime.month(.wide).year())
                    .font(.appHeadline)
                    .foregroundStyle(Color.solarTextPrimary)
                Spacer()
                Button("Keyingi oy", systemImage: "chevron.right") { viewModel.didChangeMonth(by: 1) }
                    .labelStyle(.iconOnly)
                    .frame(width: 44, height: 44)
                    .disabled(!viewModel.canGoForward)
            }
            .tint(tint)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.s4), count: 7), spacing: AppSpacing.s4) {
                ForEach(1...7, id: \.self) { day in
                    Text(DayKey.shortNames[day] ?? "")
                        .font(.caption2)
                        .foregroundStyle(Color.solarTextMuted)
                }
                ForEach(Array(viewModel.monthDays.enumerated()), id: \.offset) { _, day in
                    if let day {
                        dayCell(day, habit: habit, tint: tint)
                    } else {
                        Color.clear.frame(height: 44)
                    }
                }
            }
        }
        .solarCard()
    }

    private func notesCard(tint: Color) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s12) {
            Text("Izohlar")
                .font(.appHeadline)
                .foregroundStyle(Color.solarTextPrimary)
            ForEach(viewModel.notes) { note in
                Button { viewModel.didTapNote(note.day) } label: {
                    VStack(alignment: .leading, spacing: AppSpacing.s4) {
                        Text(note.day, format: .dateTime.day().month(.wide))
                            .font(.appCaption)
                            .foregroundStyle(tint)
                        Text(note.text)
                            .font(.appBody)
                            .foregroundStyle(Color.solarTextPrimary)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
        .solarCard()
    }

    private func dayCell(_ day: Date, habit: Habit, tint: Color) -> some View {
        let done = habit.isDone(on: day)
        let hasNote = habit.note(on: day) != nil
        let isFuture = day > .now
        let isToday = Calendar.current.isDateInToday(day)
        return Button { viewModel.didToggle(day) } label: {
            Text(day, format: .dateTime.day())
                .font(.appCaption)
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(done ? .white : (isFuture ? Color.solarTextMuted.opacity(0.5) : Color.solarTextPrimary))
                .background(isFuture ? .clear : habit.tileColor(on: day), in: .rect(cornerRadius: 12))
                .overlay {
                    if isToday { RoundedRectangle(cornerRadius: 12).strokeBorder(tint, lineWidth: 2) }
                }
                .overlay(alignment: .bottom) {
                    if hasNote {
                        Circle().fill(done ? .white : tint).frame(width: 4, height: 4).padding(.bottom, 5)
                    }
                }
        }
        .buttonStyle(.plain)
        .disabled(isFuture)
        .contextMenu {
            if !isFuture {
                Button(hasNote ? "Izohni tahrirlash" : "Izoh qo'shish", systemImage: "note.text") { viewModel.didTapNote(day) }
            }
        }
        .accessibilityLabel("\(day.formatted(.dateTime.day().month(.wide))): \(done ? "bajarilgan" : habit.count(on: day) > 0 ? "\(habit.count(on: day)) / \(habit.dailyTarget)" : "bajarilmagan")\(hasNote ? ", izoh bor" : "")")
        .accessibilityAction(named: "Izoh") { viewModel.didTapNote(day) }
    }
}


