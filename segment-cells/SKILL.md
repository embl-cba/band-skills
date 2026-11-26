---
name: segment-cells
description: Segmenting cells or nuclei in 2D or 3D, and interactive or machine-learning segmentation (Cellpose, StarDist, nnInteractive, Labkit, ilastik, PlantSeg)
keywords: segment, segmentation, nuclei, nucleus, cell detection, batch segmentation, cellpose, stardist, labkit, ilastik, plantseg, nninteractive, mask, labels, instance, tracking, trackmate
---
# Segmenting cells and nuclei on BAND

All of these are in Applications > Image Analysis unless noted. A desktop with a GPU (chosen in the portal) makes the deep-learning tools much faster.

## Quick choice
- Cells or nuclei, 2D: **CellPose3 2D**. Load the image in its window, choose a model (cyto3 for cells, nuclei for nuclei), give the approximate diameter in pixels, run.
- Cells or nuclei, 3D stack: **CellPose3 3D**, or **CellPose-SAM 3D** (no model to choose, works on many kinds of cells).
- Nuclei in 2D, inside Fiji: **Fiji**, Plugins > StarDist > StarDist 2D (2D only).
- Hard or unusual 3D structures, segmenting interactively with clicks, scribbles or boxes: **nnInteractive** (napari; reads TIFF and NIfTI, not OME-Zarr).
- Training on your own images by drawing a few labels:
  - **Fiji**, Plugins > Labkit (pixel classification, 2D and 3D, large images), or
  - **ilastik** (pixel classification, then object classification; projects are .ilp files).
- Cells in plant tissue (stained cell walls): **PlantSeg**.
- Electron microscopy: **Synapse-Net** (synaptic vesicles), MIB3 and VolSeg in Applications > RFI-vEM.

## Many images, or OME-Zarr: Nextflow on the cluster
- Many TIFF images, the same settings for all: a Nextflow pipeline with Cellpose, one GPU job per image on the BAND cluster (skill nextflow, Example 1; --model cyto3 for cells, nuclei for nuclei).
- Images converted to OME-Zarr: the Cellpose-SAM pipeline of grp-cba/nextflow-pipelines (main_cellpose_sam_zarr.nf, skill nextflow) reads OME-Zarr directly. The Cellpose GUIs and nnInteractive do not read OME-Zarr: use the original TIFF there.

## Not for segmentation
CellProfiler measures many images with a pipeline; for segmenting cells or nuclei use Cellpose or ilastik. nnInteractive is for hard or unusual 3D structures, not the first choice for cells or nuclei.

## Tracking over time
Fiji > Plugins > Tracking > TrackMate. It can segment with Cellpose or StarDist and then link the objects over time.

## Measuring afterwards
- Fiji: Analyze > Analyze Particles on a label or mask image, or the 3D tools.
- CellProfiler 4 (cp425): measures many images in batch with a pipeline.

## Tips
- In the Cellpose GUIs, save the result with File > Save (a _seg.npy file next to the image) or export the masks as PNG or TIFF from the File menu.
- Work on a copy in /scratch/<user> for large data.
