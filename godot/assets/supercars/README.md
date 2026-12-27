# ECHO SHIFT – Supercar model integration

The game loader is prepared to use the following supplied GLB models when they are present in this folder:

| Garage slot | Model file | Vehicle |
|---|---|---|
| 1 | `gt-race-supercar.glb` | GT Race Supercar |
| 2 | `super-suv.glb` | Ruby Red Super SUV |
| 3 | `electric-hypercar.glb` | Electric Hypercar |

Copy the GLB files from the user's `supercars.zip` into this folder. Godot 4 imports GLB scenes automatically. The loader keeps the existing procedural car as a fallback until the GLB files are present.

The integration changes the model orientation and vertical placement for the game, and adds runtime wheel-spin and front-wheel steering animation. The original model geometry and textures are otherwise kept intact.

## Attribution

"Supercars" by vinish.dev (https://vinish.dev/free-3d-models/supercars/), licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). Changes made: selected models are integrated into the garage loader; model orientation and placement are adjusted; wheel animation is added.

The model binaries are not included in this repository branch yet. Add the original GLB files before expecting the imported cars to appear in-game.
