//
//  LevelSetup+Levels.swift
//  ReturnToBesieger
//
//  Created by Kai Quan Tay on 29/11/26.
//

import SwiftUI

let allLevels: [LevelSetup] = [
    .init(
        name: "Hit em' back",
        instructions: "Use the wooden walls to deflect shots back at the enemy King",
        myKing: .init(isPlayerKing: true, position: .init(x: 300, y: 0), velocity: .zero),
        budget: [
            .init(
                object: WallObstacle(
                    kind: .wood,
                    hitbox: .init(size: .init(width: 80, height: 100), center: .zero, angle: .zero),
                    velocity: .zero,
                    moveable: true
                ),
                count: 1
            )
        ],
        enemyKing: .init(isPlayerKing: false, position: .init(x: -300, y: 0), velocity: .zero),
        enemyStructure: [
            ProjectileFactory(
                kind: .slinger,
                position: .init(x: -300, y: 200),
                velocity: .zero
            )
        ]
    ),
    .init(
        name: "Be opportunistic",
        instructions: "If the enemy King can't be easily hit, kill all of the attackers instead",
        myKing: .init(isPlayerKing: true, position: .init(x: 300, y: 0), velocity: .zero),
        budget: [
            .init(
                object: WallObstacle(
                    kind: .wood,
                    hitbox: .init(size: .init(width: 80, height: 100), center: .zero, angle: .zero),
                    velocity: .zero,
                    moveable: true
                ),
                count: 2
            )
        ],
        enemyKing: .init(isPlayerKing: false, position: .init(x: -300, y: 0), velocity: .zero),
        enemyStructure: [
            ProjectileFactory(
                kind: .slinger,
                position: .init(x: -300, y: 200),
                velocity: .zero
            ),
            ProjectileFactory(
                kind: .slinger,
                position: .init(x: -300, y: -200),
                velocity: .zero
            ),
            WallObstacle(
                kind: .stone,
                hitbox: .init(size: .init(width: 80, height: 200), center: .init(x: -100, y: 0), angle: .zero),
                velocity: .zero
            )
        ]
    ),
]
