# ReturnToBesieger
"Your walls are under siege! Prepare the cannons!!!"
".... what do you mean we have no cannons."

In ReturnToBesieger, your tiny little fortress is under siege, but you have no weapons! The only things you have are builders, lots of rocks, and knowledge of physics. Your job is to build walls around your fortress, reflecting your opponents attacks back at them. You have to destroy them (either by killing their king, or killing all of their attackers) before they destroy you.

## How to Play
1. Download the app from the releases tab on GitHub
2. Open the app (it's signed so it should open fine)
3. The goal of the app is to protect your king (yellow) from an attack by the enemy (purple). However, only the enemy can attack - all you can do is place walls to deflect their attacks back at them
4. Kill the enemy king OR all of the enemy's attackers to win

## Why?
I want to learn how to make a physics engine. Balls on rectangular walls is one of the simplest ways to do it :P

## Feature plan
Physics sim:
- [x] Balls
- [x] Rectangles
  - [x] Grid-aligned
  - [x] Arbitrary rotation
- [x] Movement using delta-time
- [x] Collisions
  - [x] Ball-rectangle collision detection
  - [x] Ball-ball collision detection
  - [x] Rectangle-rectangle collision detection
  - [x] Normal vector
  - [ ] Point of collision
  - [x] Perfectly elastic collisions
  - [ ] Collisions with rotation
- [x] Friction (with the floor)

Game:
- [x] Render screen
- [x] User drag and rotate
  - [x] Bound only to placeable areas
- [x] Toolbar
  - [x] Budget system
  - [x] Drag out of toolbar to place
  - [x] Drag into toolbar to remove
- [x] Fast forward
- [ ] Gameplay
  - [ ] Instruction screen
  - [ ] Win/lose screen
  - [ ] In-UI play button
- [ ] Levels
  - [ ] Teach about bouncing, maybe just one slinger, one king on each side, and one piece of wood
  - [ ] Teach about minimising damage
  - [ ] Prioritise large targets like the dragons
