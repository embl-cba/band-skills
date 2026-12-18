---
name: nextflow
description: Writing and running Nextflow pipelines on BAND, with BAND's app containers and every step as a Slurm job
keywords: nextflow, pipeline, main.nf, nextflow.config, nf-core, dsl2, cellpose-sam, cellposesam, nextflow-pipelines
---
# Nextflow on BAND

## What BAND has
- `nextflow` 26.10.4 in every desktop terminal (Java 21). Settings and caches: ~/.nextflow.
- BAND's apps are Apptainer containers in /vd-containers/<app> (the same as the menu). A pipeline step uses one with `container '/vd-containers/<app>'`.
- Every step runs as a Slurm job on the BAND cluster (8 nodes, 8 CPUs and 1 GPU each).
- Work files: /scratch/<code>/nextflow-work (create /scratch/<code> with `mkdir -p /scratch/$(basename $HOME)`). Not /tmp: each node has its own.
- The EMBL container registry (registry.git.embl.org) cannot be reached from BAND: use the containers in /vd-containers.

## Which pipeline to use: BAND's containers first, then grp-cba/nextflow-pipelines
1. If BAND's own containers (/vd-containers, the apps of the menu) can do the task: write the pipeline from the examples below.
2. Only if they cannot: use a pipeline of grp-cba/nextflow-pipelines (CBA's Nextflow pipelines, with a BAND config).
   BAND has one shared copy, the tested version: /nfs/band-agent/nextflow-pipelines (read-only, for all users; do not clone it).
   Its modules are in modules/embl-bast/<name>/main.nf (cellposesamzarr, tileconstructor, tileneighbors, preallocateemptyzarr,
   locallabelmatcher, labelsolver, writerelabeledtile, ...) and modules/nf-core/; the tiled segmentation is
   subworkflows/local/tiled_cellpose_sam_zarr/main.nf; BAND's settings for it are conf/band.config.
   Run it from a folder of the user's own (Nextflow writes its work files and logs there, never into the shared copy). On BAND:
   - main_cellpose_sam_zarr.nf: Cellpose-SAM segmentation of OME-Zarr images, on GPUs; writes label OME-Zarr images and a MoBIE table. Works on BAND (tested: its test image, 89 objects, 45 s on a GPU).
   - main_tiled_cellpose_sam_zarr.nf: Cellpose-SAM on large OME-Zarr images in tiles, stitched into one label image; writes a MoBIE table. Works on BAND (tested 2026-11-26: 9 tiles on GPUs, stitched, MoBIE table opened in Fiji). Its zarr_tools and multicut_stitching containers are in /vd-containers; BAND's second -c file points the pipeline to them.
   - main_tile_constructor.nf: uses the same zarr_tools container; not tested on its own.
   - main_regionprops_zarr.nf: needs a conda environment that exists only at EMBL (/g/cba). Does not run on BAND. Do not offer it.
   - main_eubibridge_single.nf and main_eubibridge_concatenation.nf: their container (registry.git.embl.org) is not reachable from BAND; not tested with BAND's /vd-containers/eubi-bridge.sif. To convert images use the agent's convert_to_ome_zarr instead (it uses that container).
3. If neither fits, say so; do not invent containers.

Running main_tiled_cellpose_sam_zarr.nf (tested on BAND): the same two -c files, and a CSV with one row per image:
```
dataset_id,input_image_path,tile_size_x,tile_size_y,tile_size_z,tile_overlap,resolution_level,x_min,x_max,y_min,y_max,z_min,z_max,segmentation_channels,halo,use_physical_units
sample1,/scratch/<code>/ome-zarr/sample1.ome.zarr,,,,,,,,,,,,,,
```
Empty tile sizes: 4096 x 4096 in 2D, 256 x 256 x 256 in 3D. Do not write several channels as "0;1": the pipeline breaks on the ";"; use one channel or leave it empty.
```
mkdir -p /scratch/$(basename $HOME)/segmentation-run && cd /scratch/$(basename $HOME)/segmentation-run
P=/nfs/band-agent/nextflow-pipelines
nextflow run $P/main_tiled_cellpose_sam_zarr.nf -c $P/conf/band.config -c /usr/local/share/nextflow/nextflow-pipelines-band.config \
    --input /scratch/$(basename $HOME)/input-tiled.csv --outdir /scratch/$(basename $HOME)/segmentation
```
Results: <outdir>/cellpose/<dataset_id>_merged_mask.ome.zarr (the stitched labels) and <outdir>/nf-tiled-segmentation-output-mobie.csv.

Viewing the results: in Fiji, Plugins > MoBIE > Open > Open MoBIE Collection Table... and choose the -mobie.csv file: it shows the image with the labels and their table.

Running main_cellpose_sam_zarr.nf (from the same shared copy, no clone needed).
Input: OME-Zarr images only (convert other formats first). A CSV sample sheet, e.g. /scratch/<code>/input.csv:
```
dataset_id,input_uri,segmentation_channels
sample1,/scratch/<code>/ome-zarr/sample1.zarr,
sample2,/scratch/<code>/ome-zarr/sample2.zarr,0;1
```
(segmentation_channels optional: channel numbers separated by ";"; empty: the first channels.)
```
mkdir -p /scratch/$(basename $HOME)/segmentation-run && cd /scratch/$(basename $HOME)/segmentation-run
P=/nfs/band-agent/nextflow-pipelines
nextflow run $P/main_cellpose_sam_zarr.nf -c $P/conf/band.config -c /usr/local/share/nextflow/nextflow-pipelines-band.config \
    --input /scratch/$(basename $HOME)/input.csv --outdir /scratch/$(basename $HOME)/segmentation
```
- Both -c files are needed: the second one mounts /scratch into the container (the repo's conf/band.config does not).
- Results: <outdir>/cellpose/<dataset_id>_labels.ome.zarr and <outdir>/nf-segmentation-output-mobie.csv (for MoBIE in Fiji). Work files: /scratch/<code>/nextflow.

## Rules for writing a pipeline for BAND
- Start from an example below and change as little as possible. Do not write a nextflow.config: BAND's settings (Slurm, Apptainer, caches) apply to every pipeline already. Never Docker: BAND has no Docker.
- Give each process `cpus`, `memory` and `time`. A GPU step also needs `clusterOptions '--gres=gpu:1'` and `containerOptions '--nv'`.
- Call the program inside the container with its full path, as the menu does. Cellpose: /opt/conda/envs/cellpose/bin/cellpose, its Python: /opt/conda/envs/cellpose/bin/python. For other apps do not guess the path: check it with `singularity exec /vd-containers/<app> ls /opt` or ask the user.
- Containers are read-only: BAND's settings send caches and downloaded models to the node's /tmp. Do not add `export` lines or shell variables ($PWD, $USER, ...) to script blocks: Nextflow reads `$NAME` as its own variable and the pipeline does not start. In script blocks use only `${image}`-style Nextflow values, as in the example.
- Every main.nf ends with a `workflow { }` block that calls its processes; without it Nextflow runs nothing. If you leave out a step of an example, keep the workflow block and remove only that step's line.
- Cellpose model: `cyto3` for whole cells, `nuclei` for nuclei. If the user did not say which, use cyto3 for "cells" and nuclei for "nuclei", and say how to switch (--model).
- Keep the structure of the examples: params at the top, processes, one `workflow { }` block. Nothing else is needed for Nextflow 26 (no `nextflow.enable.dsl`).
- Use only BAND apps from the list; do not invent nf-core modules or containers.

## BAND's settings (already active, no nextflow.config needed)
Every user's ~/.nextflow/config contains `includeConfig '/usr/local/share/nextflow/band.config'` which is made at the first terminal login. That file sets:
```
// BAND's Nextflow defaults. Included from
// each user's ~/.nextflow/config, the lowest priority: a pipeline's own
// nextflow.config or -c file overrides any of these.
// Every step is a Slurm job; the apps are Apptainer containers (/vd-containers).
process.executor = 'slurm'
apptainer.enabled = true
apptainer.autoMounts = true
apptainer.runOptions = '-B /scratch:/scratch'

// the containers are read-only: caches and downloaded models go to the node's /tmp
env {
    NUMBA_CACHE_DIR = '/tmp/numba-cache'
    CELLPOSE_LOCAL_MODELS_PATH = '/tmp/cellpose-models'
}
```
A pipeline's own nextflow.config overrides these. Users who had a ~/.nextflow/config before must add the includeConfig line to it themselves.

## Example 1: segment cells or nuclei with Cellpose on GPUs
main.nf:
```
// Segment cells (or nuclei) in TIFF images with Cellpose on a GPU, one Slurm
// job per image; the masks go to results/.
//   nextflow run main.nf --images 'images/*.tif' -w /scratch/$(basename $HOME)/nextflow-work
params.images = 'images/*.tif'
params.outdir = 'results'
params.model = 'cyto3'      // cyto3: whole cells; nuclei: nuclei
params.diameter = 30        // typical object diameter in pixels

process SEGMENT {
    container '/vd-containers/cellpose'
    containerOptions '--nv'
    clusterOptions '--gres=gpu:1'
    cpus 4
    memory '16 GB'
    time '1h'
    publishDir params.outdir, mode: 'copy'

    input:
    path image

    output:
    path "${image.baseName}_cp_masks.tif"

    script:
    """
    /opt/conda/envs/cellpose/bin/cellpose --image_path ${image} --pretrained_model ${params.model} \\
        --diameter ${params.diameter} --use_gpu --save_tif --no_npy --savedir .
    """
}

workflow {
    SEGMENT(channel.fromPath(params.images))
}
```
Result: one mask per image in results/ (<image>_cp_masks.tif). Run with --model nuclei for nuclei.

## Example 2: count nuclei, Cellpose and a counting step
main.nf:
```
// Count nuclei in TIFF images on BAND: Cellpose on a GPU per image (Slurm
// jobs), then one table of counts.
//   nextflow run main.nf --images 'images/*.tif' -w /scratch/$(basename $HOME)/nextflow-work
params.images = 'images/*.tif'
params.outdir = 'results'
params.diameter = 20

process SEGMENT {
    container '/vd-containers/cellpose'
    containerOptions '--nv'
    clusterOptions '--gres=gpu:1'
    cpus 4
    memory '16 GB'
    time '1h'
    publishDir params.outdir, mode: 'copy'

    input:
    path image

    output:
    path "${image.baseName}_cp_masks.tif"

    script:
    """
    /opt/conda/envs/cellpose/bin/cellpose --image_path ${image} --pretrained_model nuclei \\
        --diameter ${params.diameter} --use_gpu --save_tif --no_npy --savedir .
    """
}

process COUNT {
    container '/vd-containers/cellpose'
    cpus 1
    memory '2 GB'
    time '10m'
    publishDir params.outdir, mode: 'copy'

    input:
    path masks

    output:
    path 'counts.csv'

    script:
    """
    /opt/conda/envs/cellpose/bin/python - ${masks} <<'PY'
import sys, numpy, tifffile
with open('counts.csv', 'w') as f:
    f.write('image,nuclei\\n')
    for m in sorted(sys.argv[1:]):
        n = len(numpy.unique(tifffile.imread(m))) - 1
        f.write('%s,%d\\n' % (m.replace('_cp_masks.tif', ''), n))
PY
    """
}

workflow {
    SEGMENT(channel.fromPath(params.images))
    COUNT(SEGMENT.out.collect())
}
```

Result: results/counts.csv (image,nuclei) and one mask per image (*_cp_masks.tif). On BAND each image took about 45 s on a GPU; the steps ran on several nodes at once.

## Running it
In a desktop terminal, in the folder with main.nf:
```
mkdir -p /scratch/$(basename $HOME)/nextflow-work
nextflow run main.nf --images 'images/*.tif' -w /scratch/$(basename $HOME)/nextflow-work
```
- After a failure, fix it and add `-resume`: finished steps are not run again.
- Each step's files and logs: the work folder that the error message names (.command.sh, .command.err, .command.log). The whole run: .nextflow.log in the folder you started from.
- Watch the steps: `squeue -u $USER` (names nf-SEGMENT_(1), ...).
- Nextflow itself must keep running until the end; it stops if the desktop ends. For long runs, start Nextflow as a Slurm job of its own (run.sh, then `sbatch run.sh`):
```
#!/bin/bash
#SBATCH -c 2
#SBATCH --mem=4G
#SBATCH -t 24:00:00
#SBATCH -o nextflow-%j.out
nextflow run main.nf --images 'images/*.tif' -w /scratch/$(basename $HOME)/nextflow-work
```
- A notice "Nextflow 26.x.y is available" can be ignored.
- When finished and the results are checked: delete /scratch/<code>/nextflow-work, it can grow large.
