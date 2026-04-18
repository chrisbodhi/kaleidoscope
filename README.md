# Kaleidoscope — Dev Notes
*A game inspired by Ray Bradbury's short story "Kaleidoscope"*

---

## Core Concept

You are an astronaut blasted free of a rocket explosion, tumbling through space toward Earth's atmosphere. You have a few weak thruster bursts. You cannot escape. The only question is how you choose to spend the time remaining.

The ending is the shooting star. A child looks up. They make a wish.

What they wish for depends on you.

---

## The Grace System

A hidden float `grace` (0.0–1.0, starts at 0.5) accumulates silently throughout the fall.

- **Increases** when the player drifts freely, doesn't fight, lets themselves tumble
- **Decreases** when the player thrashes, fires thrusters excessively, tries to escape

The player is *never* shown this number. It manifests only at the very end.

### Grace → Entry Burn

| Grace | Streak color | Duration | Particle density |
|-------|-------------|----------|-----------------|
| 0–0.2 | Orange-red | 2s | Sparse, chaotic |
| 0.2–0.4 | Amber | 3s | Medium |
| 0.4–0.6 | Warm white | 4s | Medium |
| 0.6–0.8 | Blue-white | 5s | Dense |
| 0.8–1.0 | Pure cold white | 6.5s | Very dense, focused |

### Grace → The Wish

| Tier | Grace | Wish |
|------|-------|------|
| 0 | < 0.2 | *"I wish I had more time."* |
| 1 | 0.2–0.4 | *"I wish my family knows I loved them."* |
| 2 | 0.4–0.6 | *"I wish for a good harvest."* |
| 3 | 0.6–0.8 | *"I wish the children of the world are safe."* |
| 4 | > 0.8 | *"I wish for peace."* |

---

## Scene Flow

```
main.tscn
  └─ loads → space.tscn (gameplay)
			   └─ triggers → entry.tscn (atmospheric entry burn)
							  └─ fades to → ending.tscn (child + wish)
											 └─ any key → quit
```

---

## Controls

| Key | Action |
|-----|--------|
| W / ↑ | Thrust up |
| S / ↓ | Thrust down |
| A / ← | Thrust left |
| D / → | Thrust right |
| Q | Rotate counter-clockwise |
| E | Rotate clockwise |

Every thruster use chips away at grace. Stillness restores it — slowly.

---

## Physics Notes

- `RigidBody2D` for the astronaut
- `gravity_scale = 0.3` — weighty but not dramatic
- `linear_damp = 0.02` in space; increases exponentially below altitude 800
- `angular_damp = 0.05` — natural tumbling preserved
- Thrust force: 18 units (very small against the fall)

---

## Project Structure

```
kaleidoscope/
├── project.godot          — Godot 4 project config
├── input_map.cfg          — paste [input] block into project.godot
├── DEV_NOTES.md           — this file
├── scenes/
│   ├── main.tscn          — entry point
│   ├── space.tscn         — gameplay scene
│   ├── entry.tscn         — atmospheric burn climax
│   └── ending.tscn        — child + wish final screen
├── scripts/
│   ├── main.gd
│   ├── space.gd
│   ├── astronaut.gd       — player physics + thruster input
│   ├── grace_tracker.gd   — the hidden soul of the game
│   ├── entry.gd           — burn sequence, parameterized by grace
│   └── ending.gd          — wish reveal, star streak animation
└── assets/                — placeholder: sprites, audio go here
```

---

## What Needs to Be Done Next

### Assets needed
- [ ] Astronaut sprite (simple silhouette works perfectly — tiny figure, visor glint)
- [ ] Planet sprite (Earth from space, soft blue-white glow)
- [ ] Starfield texture or procedural generation in `space.gd`
- [ ] Child silhouette for ending screen
- [ ] Ambient audio: low radio static + slow breathing loop
- [ ] Entry audio: rush of air building to roar

### Code polish
- [ ] Add the `[input]` block from `input_map.cfg` into `project.godot`
- [ ] Add `GraceTracker` as an **Autoload** in Godot's Project Settings
  - Project > Project Settings > Autoload > add `res://scripts/grace_tracker.gd` as `GraceTracker`
- [ ] Procedural starfield in space.gd (scatter random Sprite2Ds or use a shader)
- [ ] Camera follow for Astronaut with gentle lag
- [ ] Add collision shape to Astronaut node (CapsuleShape2D, ~16x32)
- [ ] Test grace accumulation edge cases (what if player never touches controls?)
- [ ] Audio: load actual AudioStream resources into AudioStreamPlayer nodes

### Feel / atmosphere
- [ ] Screen-edge vignette (darkens toward edges, deepens isolation)
- [ ] Very slow chromatic aberration on astronaut (shader) that increases near entry
- [ ] Subtle starfield shimmer
- [ ] Ending: fade-in the child slowly before the streak, not simultaneously
- [ ] Consider: can we hear other crew members' voices as distant radio crackle early in the fall?

---

## On the Story

Bradbury's "Kaleidoscope" ends with a man burning up in the atmosphere, seen as a shooting star by a child who makes a wish. The horror and the beauty are inseparable. The game tries to honor that: the player *is* the wish mechanism. Their acceptance or panic is what becomes beauty or ugliness in the sky.

The score is never shown. The game is over. All that remains is what the child believed.
