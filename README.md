# Neural Lite (`unishade.neural`)

![Status](https://shields.io)
![Platform](https://shields.io)
![Runtime](https://shields.io)
![Backend](https://shields.io)

**An experimental Unishade add-on** powered by an ultra-lightweight neural network (2–3 convolutions, ESPCN-style) designed to inject fine detail into game frames at minimal performance cost.

> ⚠️ **Disclaimer:** This is intentionally low-fidelity and **is NOT DLSS / FSR**: there are no motion vectors, no frame generation, and the game does not render at a lower internal resolution.

---

## 🖼️ Visual Showcase & Comparisons

*(Tip: Replace the placeholders below with actual screenshots or GIFs captured using the **View** modes in the Unishade menu)*

| Original Frame | Neural Output (`2x`) | Extracted Detail Only |
| :---: | :---: | :---: |
| ![Original](docs/images/placeholder-original.png) | ![Neural Output](docs/images/placeholder-output.png) | ![Detail](docs/images/placeholder-detail.png) |
| *Standard native game image* | *Raw upscaled network prediction* | *High-frequency detail isolated & applied* |

---

## ⚙️ How It Works

Because only the **high-frequency detail** is extracted and blended back into the live frame—rather than replacing the entire image—there is **zero ghosting or temporal lag**, even if the inference thread falls a frame or two behind.

