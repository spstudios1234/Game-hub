# Game Hub Studio

A browser-based 3D scene editor starter built for mobile and desktop browsers.

## Features
- Three.js 3D viewport with orbit and zoom
- Hierarchy and Inspector panels
- Add cubes, spheres, cylinders, cones, toruses and lights
- Edit transforms, visibility and material properties
- Duplicate and delete objects
- Save scene locally in this browser
- Export scene as a JSON project file
- Responsive layout for tablets and phones

## Run
Open `index.html` in a modern browser with an internet connection. Three.js is loaded from jsDelivr.

## GitHub Pages
Repository Settings → Pages → Deploy from a branch → `main` → `/ (root)` → Save.

This is an early editor prototype, not a complete Unity replacement. Local Save stores data in the current browser; Export downloads a portable JSON scene.

## Cloud gaming roadmap

See [CLOUD-GAMING-STATUS.md](CLOUD-GAMING-STATUS.md) for the current implementation status and [CLOUD-HOST-AGENT-PLAN.md](CLOUD-HOST-AGENT-PLAN.md) for the secure host-agent architecture and implementation order. The Hugging Face GPU test is diagnostic only; it is not a persistent game host.
