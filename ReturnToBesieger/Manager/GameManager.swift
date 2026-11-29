//
//  GameManager.swift
//  ReturnToBesieger
//
//  Created by Kai Quan Tay on 27/11/26.
//

import SwiftUI

@Observable
class GameManager: PhysicsManager, PhysicsManagerDelegate {
    /// Whether physics are active or not
    var physicsEnabled: Bool = false
    /// The rate at which physics runs, i.e. the number of simulation seconds per real world second
    var timeRate: CGFloat = 1
    /// A backup of the objects, used to restore the positions of everything upon reset
    @ObservationIgnored var objectsBackup: [any PhysicsObject] = []
    /// The current level setup, if any
    private(set) var level: LevelSetup?
    /// The index of the level that the user is currently at
    var levelIndex: Int = -1
    /// The current phase within the level
    var levelPhase: LevelPhase = .placeWalls
    /// The current budget
    var currentBudget: [BudgetItem] = []

    func loadNextLevel() {
        levelIndex += 1
        load(level: allLevels[levelIndex])
    }

    override func update(dt: TimeInterval) {
        guard physicsEnabled else { return }

        // update any projectile factories
        let king = objects.first { $0.id == level?.myKing.id }
        let now = Date.now
        var newObjects: [any PhysicsObject] = []
        for (index, object) in objects.enumerated() {
            guard var factory = object as? ProjectileFactory,
                  now.timeIntervalSince(factory.lastFire) * timeRate > factory.fireInterval,
                  factory.currentHealth > 0 // must be alive
            else { continue }
            // face to king
            if let king, factory.rotateToFaceEnemyKing {
                let factoryToKing = king.hitbox.center - factory.hitbox.center
                factory.updateAngle(to: -factoryToKing.angle + Angle.degrees(.random(in: -1..<1)))
            }
            // create a new object
            let newProjectile = factory.createProjectile()
            newObjects.append(newProjectile)
            factory.lastFire = now
            objects[index] = factory
        }
        objects += newObjects

        super.update(dt: dt * timeRate)

        // if no projectile factories are left alive, the user wins
        if !objects.contains(where: { ($0 as? ProjectileFactory)?.isAlive == true }) {
            endSimulation()
            levelPhase = .win
        }
    }

    func startSimulation(timeRate: CGFloat = 1) {
        physicsEnabled = true
        if levelPhase == .placeWalls {
            objectsBackup = objects
        }
        levelPhase = .playing
        self.timeRate = timeRate
    }

    func endSimulation() {
        physicsEnabled = false
        levelPhase = .paused
        timeRate = 1
    }

    func resetToBackup() {
        endSimulation()
        objects = objectsBackup
        levelPhase = .placeWalls
        timeRate = 1
    }

    func resetTotally() {
        endSimulation()
        if let level {
            load(level: level)
        }
    }

    func load(level: LevelSetup) {
        endSimulation()
        self.level = level
        self.objects = []
        self.objectsBackup = []
        self.timeRate = 1
        delegate = self

        // load all of the objects in
        self.currentBudget = level.budget
        self.objects = level.enemyStructure + [
            level.myKing,
            level.enemyKing
        ]

        // update any projectile factories
        for (index, object) in objects.enumerated() {
            guard var factory = object as? ProjectileFactory,
                  factory.rotateToFaceEnemyKing
            else { continue }
            // face to king
            let factoryToKing = level.myKing.hitbox.center - factory.hitbox.center
            factory.updateAngle(to: -factoryToKing.angle)
            objects[index] = factory
        }

        levelPhase = .placeWalls
    }
}

extension GameManager {
    func objectsShoudlCollide(object1: any PhysicsObject, object2: any PhysicsObject) -> Bool {
        // during wall placement, everything collides
        guard levelPhase != .placeWalls else { return true }
        // walls don't intersect with other walls
        if object1 is WallObstacle, object2 is WallObstacle {
            return false
        }
        // dead things dont interact
        if  (object1 as? any KillableObject)?.currentHealth ?? 1 <= 0 ||
            (object2 as? any KillableObject)?.currentHealth ?? 1 <= 0 {
            return false
        }

        guard let (wall, ball) = (object1, object2) as? (WallObstacle, BallProjectile)
                              ?? (object2, object1) as? (WallObstacle, BallProjectile),
              wall.oneWay
        else {
            return true
        }

        // determine the direction vector of the right of the wall, accounting for rotation
        let permitDirection = CGPoint(x: 1, y: 0).rotating(acw: wall.hitbox.angle)
        let ballInPermitDirection = ball.velocity.dot(permitDirection) > 0

        // if ball is in permit direction, do not collide as we allow in that direction.
        return !ballInPermitDirection
    }

    func objectsDidCollide(object1: any PhysicsObject, object2: any PhysicsObject) {
        guard let level else { return }
        if object1.id == level.myKing.id || object2.id == level.myKing.id {
            // king hit!!!
            print("MY KING HIT")
        }
        if object1.id == level.enemyKing.id || object2.id == level.enemyKing.id {
            // king hit!!!
            print("ENEMY KING HIT")
        }
        // TODO: process if archers are hit
    }

    func objectDidExitBounds(object: any PhysicsObject) {
        // if this is during placement and its in the tray, delete it
        if levelPhase == .placeWalls, let budgetIndex = level?.budget.firstIndex(where: { object.isReposition($0.object) }) {
            // refund the budget item
            currentBudget[budgetIndex].count += 1
        }

        // remove the object
        objects.removeAll(where: { $0.id == object.id })
    }

    func objectDidDie(object: any KillableObject) {
        print("OBJECT DIED: \(object)")
        guard let king = object as? King else { return }
        endSimulation()
        if king.isPlayerKing {
            levelPhase = .lose
        } else {
            levelPhase = .win
        }
    }

    /// Adds an instance of the object
    func addInstance(budgetIndex: Int, location: CGPoint = .zero) {
        guard !physicsEnabled, currentBudget[budgetIndex].count > 0 else { return }
        var newObject = currentBudget[budgetIndex].object
        newObject.id = UUID()
        newObject.updateCenter(to: location)
        objects.append(newObject)
        self.currentBudget[budgetIndex].count -= 1
    }
}
