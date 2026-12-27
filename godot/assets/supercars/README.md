# ECHO SHIFT – Supercar model integration

The Android build workflow downloads the original supercar pack from the model creator's public download endpoint, verifies it against the SHA-256 checksum of the supplied archive, and stages all nine GLB files in this folder before Godot imports the project.

The garage currently uses these three models:

| Garage slot | Model file | Vehicle |
|---|---|---|
| 1 | `gt-race-supercar.glb` | GT Race Supercar |
| 2 | `super-suv.glb` | Ruby Red Super SUV |
| 3 | `electric-hypercar.glb` | Electric Hypercar |

The other six GLBs are staged for future garage expansion. The loader retains the existing fallback model if an imported model is missing.

The imported model is rotated to face the race direction and lowered to align its ground-level origin with the player pivot. Wheel rotation uses the model's YXZ rotation order, with opposite spin direction on right-hand wheels and steering on the front axle.

## Attribution

"Supercars" by vinish.dev (https://vinish.dev/free-3d-models/supercars/), licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). Changes made: selected models are integrated into the garage loader; model orientation and placement are adjusted; runtime wheel rotation and front-wheel steering are added.

The original `LICENSE.txt` and `CREDITS.txt` are copied into this folder during the Android build.
