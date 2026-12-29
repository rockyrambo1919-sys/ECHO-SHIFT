# ECHO SHIFT – Supercar model integration

The Android build workflow downloads the original supercar pack from the model creator's public download endpoint, verifies it against the SHA-256 checksum of the supplied archive, and stages all nine GLB files in this folder before Godot imports the project.

All nine models are connected to the garage selector:

| Garage slot | Model file | Vehicle |
|---|---|---|
| 1 | `gt-race-supercar.glb` | GT Race Supercar |
| 2 | `super-suv.glb` | Ruby Red Super SUV |
| 3 | `electric-hypercar.glb` | Electric Hypercar |
| 4 | `v12-grand-tourer.glb` | V12 Grand Tourer |
| 5 | `electric-super-gt.glb` | Electric Super GT |
| 6 | `american-v8-supercar.glb` | American V8 Supercar |
| 7 | `front-engine-track-supercar.glb` | Front-Engine Track Supercar |
| 8 | `wedge-supercar.glb` | Wedge Supercar |
| 9 | `four-door-super-saloon.glb` | Four-Door Super Saloon |

Each race also spawns five different imported supercar opponents. The loader retains procedural fallback geometry if an imported asset is unavailable.

The imported player model is rotated to face the race direction and lowered to align its ground-level origin with the player pivot. Wheel rotation uses the model's YXZ rotation order, with opposite spin direction on right-hand wheels and steering on the front axle.

## Attribution

"Supercars" by vinish.dev (https://vinish.dev/free-3d-models/supercars/), licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). Changes made: all nine models are integrated into the garage selector; five are used as race opponents; model orientation and placement are adjusted; runtime wheel rotation and front-wheel steering are added.

The original `LICENSE.txt` and `CREDITS.txt` are copied into this folder during the Android build.
