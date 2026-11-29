//
//  GameView.swift
//  ReturnToBesieger
//
//  Created by Kai Quan Tay on 23/11/26.
//

import SwiftUI
import Combine

struct GameView: View {
    @State var physics: GameManager = .init(
        objects: []
    )

    @State var gameClock = Timer.publish(every: 1/60, on: .main, in: .common).autoconnect()

    var isLastLevel: Bool {
        physics.levelIndex + 1 >= allLevels.count
    }

    var body: some View {
        HStack(spacing: 0) {
            simulationView
                .frame(width: simulationSize.width)
                .zIndex(physics.levelPhase == .placeWalls ? 100 : 0)

            inventoryView
                .frame(width: 200)
        }
        .foregroundStyle(.black)
        .overlay {
            switch physics.levelPhase {
            case .placeWalls, .playing, .paused: EmptyView()
            case .win:
                winView
            case .lose:
                loseView
            }
        }
        .onAppear {
            physics.loadNextLevel()
        }
    }

    var winView: some View {
        ZStack {
            Color.black
                .opacity(0.5)

            VStack(spacing: 20) {
                Text("The Castle Stands!!")
                    .font(.system(size: 80))
                    .foregroundStyle(.green)
                Text("You have successfully driven away the enemy King")
                    .font(.system(size: 20))

                if isLastLevel {
                    Text("This is the last level. Thank you for playing!")
                        .font(.system(size: 20))
                }

                Spacer()
                    .frame(height: 100)

                HStack(spacing: 50) {
                    Button {
                        physics.resetTotally()
                    } label: {
                        Text("Restart Level")
                            .padding(50)
                    }
                    if !isLastLevel {
                        Button {
                            physics.loadNextLevel()
                        } label: {
                            Text("Next level")
                                .padding(50)
                        }
                        .buttonStyle(.borderedProminent)
                    } else {
                        Button {
                            physics.levelIndex = -1
                            physics.loadNextLevel()
                        } label: {
                            Text("Return to first level")
                                .padding(50)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .padding(100)
            .background {
                RoundedRectangle(cornerRadius: 50)
                    .fill(.background)
                    .stroke(.green, lineWidth: 10)
            }
        }
    }

    var loseView: some View {
        ZStack {
            Color.black
                .opacity(0.5)

            if let level = physics.level {
                VStack(spacing: 20) {
                    Text("The Castle has Fallen")
                        .font(.system(size: 80))
                        .foregroundStyle(.red)
                    Text(level.name)
                        .font(.system(size: 50))
                    Text(level.instructions)
                        .font(.system(size: 20))

                    if isLastLevel {
                        Text("This is the last level in the game")
                            .font(.system(size: 20))
                            .italic()
                    }

                    Spacer()
                        .frame(height: 100)

                    HStack(spacing: 50) {
                        Button {
                            physics.resetTotally()
                        } label: {
                            Text("Try again?")
                                .padding(50)
                        }
                        .buttonStyle(.borderedProminent)
                        if !isLastLevel {
                            Button {
                                physics.loadNextLevel()
                            } label: {
                                Text("Next level")
                                    .padding(50)
                            }
                        } else {
                            Button {
                                physics.levelIndex = -1
                                physics.loadNextLevel()
                            } label: {
                                Text("Return to first level")
                                    .padding(50)
                            }
                        }
                    }
                }
                .padding(100)
                .background {
                    RoundedRectangle(cornerRadius: 50)
                        .fill(.background)
                        .stroke(.red, lineWidth: 10)
                }
            }
        }
    }

    var simulationView: some View {
        ZStack {
            HStack(spacing: 0) {
                Color(rgb: "5c7305")
                Color(rgb: "7cac04")
            }
            ForEach(physics.objects, id: \.id) { object in
                PhysicsObjectView(object: object, manager: physics)
            }
        }
        .overlay(alignment: .top) {
            if let level = physics.level {
                VStack(spacing: 20) {
                    Text(level.name)
                        .font(.largeTitle)

                    Text(level.instructions)
                        .font(.title3)
                }
                .padding(50)
            }
        }
        .onReceive(gameClock) { _ in
            physics.update(dt: 1/60)
        }
        .coordinateSpace(.named("game"))
        .dropDestination(for: String.self) { items, session in
            guard let level = physics.level else { return }
            for item in items {
                guard let index = Int(item),
                      index >= 0,
                      index < level.budget.count else { continue }

                physics.addInstance(
                    budgetIndex: index,
                    location: (session.location - .init(x: simulationSize.width/2, y: simulationSize.height/2)).vflip()
                )
            }
        }
    }

    var inventoryView: some View {
        ZStack {
            Color(white: 0.7)
            VStack(spacing: 30) {
                Text("""
Click/drag to add,
drag to move,
scroll to rotate,
drag back here to delete
"""
                )
                .multilineTextAlignment(.center)

                if let budget = physics.level?.budget {
                    ForEach(budget.enumerated(), id: \.offset) { (index, budgetItem) in
                        BudgetItemView(budgetItem: budgetItem, index: index, manager: physics)
                    }
                }

                Spacer()

                HStack {
                    if physics.physicsEnabled {
                        Button {
                            physics.endSimulation()
                        } label: {
                            GroupBox {
                                Image(systemName: "pause")
                                    .padding()
                            }
                            .frame(width: 50, height: 50)
                            .backgroundStyle(Color.accentColor)
                        }
                    } else {
                        Button {
                            physics.startSimulation()
                        } label: {
                            GroupBox {
                                Image(systemName: "play")
                                    .padding()
                            }
                            .frame(width: 50, height: 50)
                            .backgroundStyle(Color.accentColor)
                        }
                    }

                    Button {
                        if physics.timeRate == 1 {
                            physics.timeRate = 2
                        } else {
                            physics.timeRate = 1
                        }
                    } label: {
                        GroupBox {
                            if physics.timeRate == 1 {
                                Image(systemName: "chevron.forward.2").padding()
                            } else {
                                Text("\(Int(physics.timeRate))x")
                            }
                        }
                        .frame(width: 50, height: 50)
                        .backgroundStyle(.background)
                    }

                    Button {
                        physics.resetToBackup()
                    } label: {
                        GroupBox {
                            Image(systemName: "arrow.clockwise").padding()
                        }
                        .frame(width: 50, height: 50)
                        .backgroundStyle(.background)
                    }
                }
                .foregroundStyle(Color.black)
                .buttonStyle(.plain)
                .background {
                    Color.white
                }
            }
            .padding(.all, 40)
        }
    }
}

struct BudgetItemView: View {
    var budgetItem: BudgetItem
    var index: Int
    var manager: GameManager

    var body: some View {
        Group {
            PhysicsObjectView(object: budgetItem.object, manager: manager)
        }
        .overlay(alignment: .bottomTrailing) {
            Text("\(budgetItem.count)")
                .foregroundStyle(.black)
                .padding(5)
                .background {
                    Circle().fill(.white)
                }
        }
        .draggable("\(index)") {
            PhysicsObjectView(object: budgetItem.object, manager: manager)
        }
        .onTapGesture {
            manager.addInstance(budgetIndex: index)
        }
        .opacity(budgetItem.count > 0 ? 1 : 0.7)
        .grayscale(budgetItem.count > 0 ? 0 : 1.0)
        .shadow(color: budgetItem.count > 0 ? .green : .clear, radius: 20)
        .overlay {
            if budgetItem.count == 0 {
                Image(systemName: "xmark")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.red)
            }
        }
    }
}

extension Color {
    init(rgb hexString: String, fallback: Color = .clear) {
        let hex = hexString
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        guard hex.count == 6,
              let value = UInt64(hex, radix: 16) else {
            self = fallback
            return
        }

        let red = Double((value >> 16) & 0xFF) / 255.0
        let green = Double((value >> 8) & 0xFF) / 255.0
        let blue = Double(value & 0xFF) / 255.0

        self = Color(red: red, green: green, blue: blue)
    }
}
