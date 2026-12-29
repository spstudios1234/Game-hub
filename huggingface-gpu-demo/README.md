---
title: Game Hub GPU Test
emoji: 🎮
colorFrom: indigo
colorTo: purple
sdk: gradio
sdk_version: 5.50.0
python_version: 3.10
app_file: app.py
pinned: false
---

# Game Hub GPU Test

A small diagnostic demo for testing whether a Hugging Face ZeroGPU allocation is available.

This is a GPU compute test only. It does not stream games or provide a persistent GPU server.

Choose ZeroGPU hardware in the Space settings. Access is shared and quota-limited.

Press Run GPU test to request a short GPU allocation and run a small matrix multiplication benchmark.
