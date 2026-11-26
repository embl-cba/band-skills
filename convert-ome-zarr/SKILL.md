---
name: convert-ome-zarr
description: Converting images to OME-Zarr or OME-TIFF (or back), from microscope formats such as CZI, LIF, ND2 or TIFF
keywords: convert, conversion, export, save as, eubi, eubi-bridge, batch, to zarr, to ome-zarr, to tiff, ome-tiff, czi, lif, nd2, oib, lsm, bioformats, bio-formats
---
# Converting to OME-Zarr (or OME-TIFF) on BAND

## When the user asks you to convert: do it
If the user asks how to convert it themselves (a terminal command, a script, a Slurm job), do not convert anything: answer with the terminal instructions further below.

Use the tool convert_to_ome_zarr with the full paths; do not answer with these instructions. It runs in the background with EuBI-Bridge 0.4.2 from BAND's container /nfs/containers/eubi-bridge.sif and writes OME-Zarr to /scratch/<user>/ome-zarr (or ~/ome-zarr if the user has no folder on /scratch). Existing data is never overwritten. It is finished when it is listed as finished under Conversions, then it can be opened in Fiji with open_in_app.

## Where a conversion runs: this desktop or the BAND cluster
- On this desktop: for small images. It uses half of the desktop's CPUs and stops if the desktop ends.
- On the BAND cluster: a separate Slurm job with 8 CPUs and 32 GB, one at a time per user. The desktop stays fast and the job continues if the desktop is closed. It may wait in the queue.
- If a file is larger than half of the desktop's memory, the tool itself asks the user which one to use. Do not ask this yourself and do not choose for the user.
- The user can also say it directly: "convert it on the cluster" or "convert it on this desktop".
- If a desktop conversion stops because it needs more memory, the agent offers to run it on the cluster.
- To stop a cluster conversion: `scancel <job id>`. Its log is in ~/.config/band-local-ai/conversions.

As a job of your own, from a desktop terminal (job.sh, then `sbatch job.sh`):

```
#!/bin/bash
#SBATCH -c 8
#SBATCH --mem=32G
#SBATCH -t 24:00:00
#SBATCH -o convert-%j.out
apptainer exec -B /scratch:/scratch /nfs/containers/eubi-bridge.sif eubi to_zarr INPUT --output_path OUTPUT_FOLDER \
    --skip_dask True --max_processes 1 --tensorstore_data_copy_concurrency 8 --max_concurrency 8 \
    --queue_size 1 --region_size_mb 32 --max_concurrent_downscale_layers 1 \
    --bf_read_concurrency 1 --bf_tile_size_mb 32 --max_retries 0
```

Use --skip_dask True and --max_processes 1: with them a 2 GB image needed 0.6 GB of memory, without them 2.7 GB (and much more with older versions). INPUT and OUTPUT_FOLDER must be in the home directory or /scratch/<user>, not /tmp.

The sections below are for users who ask how to do it themselves.

## In a terminal, with EuBI-Bridge (recommended; also whole folders)
EuBI-Bridge 0.4.2 is a container on BAND, /nfs/containers/eubi-bridge.sif (the same the agent uses):

```
apptainer exec -B /scratch:/scratch /nfs/containers/eubi-bridge.sif eubi to_zarr INPUT --output_path OUTPUT_FOLDER --skip_dask True --max_processes 1
```

- Always through this container. The old conda environment /scratch/miniforge3/envs/eubizarr (EuBI-Bridge 0.1) is not used any more: it kept only the first image of some multi-image files.
- `-B /scratch:/scratch` makes /scratch visible in the container; the home directory is visible anyway.
- Options changed in 0.4: --max_workers is now --max_processes. List them with `apptainer exec /nfs/containers/eubi-bridge.sif eubi to_zarr --help`.

- INPUT is one image file, or a folder: then every image in it is converted. Only some files: -i "*.czi".
- The result is OUTPUT_FOLDER/<name>.ome.zarr, OME-Zarr version 0.4 (opens in Fiji and QuPath), with lower resolutions added.
- For OME-Zarr version 0.5 add --zarr_format 3 (opens in Fiji, not in QuPath).
- Reads CZI, LIF, ND2, OME-TIFF, TIFF and other Bio-Formats types.
- Several files that are parts of one dataset (channels or time points in the file names): see --channel_tag, --time_tag and --concatenation_axes in `eubi to_zarr --help`.
- It keeps its settings in ~/.eubi_bridge_apptainer.
- A file with several images (scenes, series) gives one result per image: <name>_scene0.ome.zarr, <name>_scene1.ome.zarr, ... A scene is a separate image (for example another position or area of the slide), not a channel, time point or z-plane: channels, z and time stay together inside each OME-Zarr.

## After converting: what to suggest
- View: Fiji (opens OME-Zarr in BigDataViewer) or QuPath (OME-Zarr 0.4). The agent can open it for the user.
- Segment the OME-Zarr images: the Cellpose-SAM Nextflow pipeline (skill nextflow), which reads OME-Zarr directly. The Cellpose GUIs, ilastik and nnInteractive work on the original TIFF instead.
- Do not suggest CellProfiler for segmentation.

## In a terminal, with QuPath's converter (single images, crops)
Writes OME-Zarr version 0.4 or OME-TIFF; the extension of the output decides which:

```
singularity exec -B /scratch:/scratch /nfs/containers/qupath /opt/qupath/QuPath/bin/QuPath convert-ome INPUT OUTPUT.ome.zarr
```

- Use OUTPUT.ome.tiff for OME-TIFF.
- Useful options: --series=N (which image of a multi-image file), -z 1-10 (z-slices), -t 1 (time points), -r x,y,w,h (crop), -y 4 (pyramid levels), --overwrite.
- Input and output must be in the home directory or /scratch.

## In Fiji (with the image open)
- File > Save As > HDF5/N5/Zarr/OME-NGFF ... (choose OME-NGFF / Zarr), or
- Plugins > MoBIE > Create > Save Current Image as OME-Zarr...

## From OME-Zarr to TIFF
Open it in Fiji (File > Import > OME-Zarr..., as an ImageJ image) and use File > Save As > Tiff... This loads the whole image into memory: for very large data, crop or choose a lower resolution first.

## Tips
- Big conversions: write to /scratch/<user>, not the home directory.
- Microscope image files often contain several images (series); check which one you need.
