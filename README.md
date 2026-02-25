# UI Smooth Distortion Shader (Unity URP)

A smooth UI distortion shader built for Unity URP.

This project demonstrates how to create animated UV distortion effects using:
- Sin & Cos wave distortion
- Smooth procedural value noise
- Fragment-based UV displacement
- Real-time animation using time

Designed for learning, experimentation, and direct use in production projects.

---

## Tutorial Video

Watch the full step-by-step tutorial here:


---

## Features

- UI-compatible (URP)
- Lightweight fragment-based distortion
- Adjustable distortion strength
- Adjustable speed
- Adjustable frequency
- Procedural smooth noise
- Easy to integrate into existing UI

---

## Project Structure

ShaderTutorial/
- bg-image
- fire-a--image
- fire-b-image
- item-container-image
- UIDistortedURP.shader (Base version)
- UIDistortedURPCompleted.shader (Final tutorial version)
- UIDistortedURPCompleted-High.material
- UIDistortedURPCompleted-Low.material
- urp-smooth-shader-scene (Demo scene)
---

## How It Works

The shader applies distortion by modifying UV coordinates inside the fragment shader:

```hlsl
float2 distortedUV = i.uv + wobble * _DistortionStrength;