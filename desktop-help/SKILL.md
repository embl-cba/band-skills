---
name: desktop-help
description: Problems with the BAND desktop itself - text too small, screen size, copy and paste, desktop time limit, GPU or memory, slow apps
keywords: text size, font, too small, tiny, copy and paste, copy-paste, paste, clipboard, time limit, expired, ended, memory, out of memory, gpu, slow, crash, crashed, resolution, screen size, zoom, band agent
---
# Help with the BAND desktop

## Text or everything too small
- Applications > Accessories > Text Size: 125-200%. GNOME apps change at once; other apps when started again; Java apps (Fiji, QuPath etc) from the next desktop.
- Browser zoom (Ctrl/Cmd +) now enlarges the desktop too; it adapts after a moment.
- The desktop follows the size of the browser window; a full-screen browser gives the most space.

## Copy and paste between your computer and the desktop
Press Ctrl+Alt+Shift (on a Mac: Ctrl+Option+Shift) to open the Guacamole menu. Paste text into its clipboard box to use it in the desktop, or copy in the desktop and take it from there. Close the menu with the same keys.

## Desktop time, CPUs, memory, GPU
- These are chosen in the BAND portal when the desktop is started (up to 14 days). When the time runs out the desktop ends; files in the home directory and /scratch stay, open windows and unsaved work are lost.
- Apps that use the GPU (Cellpose, nnInteractive, ChimeraX) need a desktop started with 1 GPU.
- An app that closes by itself while working on large data has often run out of memory: start a desktop with more memory.

<!-- ## BAND Agent
BAND Agent is being tested and is not in the menu yet. It is started in a terminal with: band-agent (needs a desktop with a GPU). The first start takes about two minutes, later ones less than a minute. -->
