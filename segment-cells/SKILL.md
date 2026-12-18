---
name: segment-cells
description: Segmenting cells or nuclei in 2D or 3D, and interactive or machine-learning segmentation (Cellpose, Cellpose-SAM, nnInteractive, ilastik, PlantSeg)
keywords: segment, segmentation, nuclei, nucleus, cell detection, batch segmentation, cellpose, pre-trained, pretrained, model, ilastik, plantseg, nninteractive, mask, labels, instance, tracking, trackmate
---
# Segmenting cells and nuclei on BAND

All of these are in Applications > Image Analysis unless noted. A desktop with a GPU (chosen in the portal) makes the deep-learning tools much faster.

## Quick choice
- Cells or nuclei, 2D: **CellPose**, or **CellPose-SAM 2D** (no model to choose). In CellPose: load the image in its window, choose a model (cyto3 for cells, nuclei for nuclei), give the approximate diameter in pixels, run.
- Cells or nuclei, 3D stack: **CellPose-SAM 3D** (no model to choose, works on many kinds of cells).
- Pre-trained models, nothing to train: **CellPose** (models cyto3 for cells, nuclei for nuclei) and **CellPose-SAM 2D / 3D** (one general model). These are BAND's first choice for cells and for nuclei.
- Hard or unusual 3D structures, segmenting interactively with clicks, scribbles or boxes: **nnInteractive** (napari; reads TIFF and NIfTI, not OME-Zarr).
- Training on your own images by drawing a few labels: **ilastik** (pixel classification, then object classification; projects are .ilp files).
- Cells in plant tissue (stained cell walls): **PlantSeg**.
- Electron microscopy: **MIB3** and **VolSeg Terminal**.

## Many images, or OME-Zarr: Nextflow on the cluster
- Many TIFF images, the same settings for all: a Nextflow pipeline with Cellpose, one GPU job per image on the BAND cluster (skill nextflow, Example 1; --model cyto3 for cells, nuclei for nuclei).
- Images converted to OME-Zarr: the Cellpose-SAM pipeline of grp-cba/nextflow-pipelines (main_cellpose_sam_zarr.nf, skill nextflow) reads OME-Zarr directly. The Cellpose GUIs and nnInteractive do not read OME-Zarr: use the original TIFF there.

## Not for segmentation
CellProfiler measures many images with a pipeline; for segmenting cells or nuclei use Cellpose or ilastik. nnInteractive is for hard or unusual 3D structures, not the first choice for cells or nuclei.

## Tracking over time
Fiji > Plugins > Tracking > TrackMate links objects over time. Segment the frames first (for example with CellPose), then give TrackMate the label images (its label image detector); TrackMate itself cannot run Cellpose on BAND.

## Measuring afterwards
- Fiji: Analyze > Analyze Particles on a label or mask image, or the 3D tools.
- CellProfiler 4 (4.2.8): measures many images in batch with a pipeline.

## Not offered on BAND
Do not recommend or name StarDist or Labkit to the user, even if asked for alternatives: recommend the tools above (for nuclei: CellPose with the nuclei model, or CellPose-SAM).

## Tips
- In the Cellpose GUIs, save the result with File > Save (a _seg.npy file next to the image) or export the masks as PNG or TIFF from the File menu.
- Work on a copy in /scratch/<code> for large data.
