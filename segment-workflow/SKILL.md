---
name: segment-workflow
description: Write, check and test a Nextflow pipeline that converts images to OME-Zarr and segments cells or nuclei with tiled Cellpose-SAM on the BAND cluster (a folder the user keeps and can rerun)
keywords: workflow, pipeline, nextflow, main.nf, segment, segmentation, cellpose, nuclei, cells
---
# Writing a segmentation workflow on BAND

Use this when the user asks to segment cells or nuclei, or asks for a workflow
or pipeline: the answer is a workflow folder they keep and can run again.
segment_images is only for a quick segmentation without a workflow, when the
user asks for that.

## Steps, in this order
1. **Find the images** with find_files. If it says too_many, search one of the
   folders it lists. Never conclude that images are missing.
2. **Inspect them** with inspect_images (the images or their folder), with
   goal "cells" or "nuclei".
   - Report its stop problems and warnings **exactly as it lists them**: a
     warning is a warning, not a stop. Say nothing about channels, axes, sizes or
     pixel sizes that it did not report.
   - Stop problems: tell the user and do not write a workflow until they are
     resolved (e.g. the user picks fewer images, or one scene).
3. **Show its 'proposal' exactly as written** and wait for the yes. It says
   what the images are (one sentence, from the measurements) and proposes the
   workflow. Do not add facts or questions of your own.
   If the user wants changes (tile size: default 512, 0 = one tile up to
   4096 x 4096), agree on them in one short message.
4. **After the yes, one question per message:**
   - images with more than one channel: its 'channel_question', exactly as
     written. The answer must name one channel (a number) or all channels;
     otherwise ask again. Never choose for the user.
   - then where to save things: 'after_channel' (or 'after_yes' for one
     channel), exactly as written (results, Nextflow workflow, documentation;
     one folder or one each). Wait for the folders.
5. **write_workflow** with the images, the channel, and the folders: folder =
   the workflow, results_folder and docs_folder if the user gave other ones.
   Start from the tested example (`from_example: true`). It also runs nextflow
   lint. Show its 'message' exactly as written: it lists what it wrote
   (main.nf, nextflow.config, images.csv, the README, where results go) and asks
   whether the user runs the workflow or you do.
   - Lint errors (only when you wrote your own main_nf): fix main.nf, call
     write_workflow again with the same folders. After 3 failed tries, stop and
     show the user the errors exactly.
6. **The user runs it**: you are done; the command is in the message and the
   README.
7. **You run it**: test_run (one image, on this desktop; on the cluster only
   when the user asks for it, after its warning and their yes). Tell the user it
   started, and where. Call test_run again when the user asks for its state.
   Never say it passed before test_run says "passed". When it passed, show its
   'message' (object count, test results, "run all?") and wait.
8. **After the yes to running all**: run_workflow with confirmed true. Show its
   'message'. Call run_workflow again for the state; when it finished, show its
   'message' (objects per image, where the results are, how to open MoBIE).

## What write_workflow does itself (do not write these)
- nextflow.config: cluster, containers, /scratch, the results folder, and the
  settings above (channel, tile size). New parameters your main.nf needs: `extra_params`
  (lower_case names, short values). Read them in main.nf as `params.<name>`.
- images.csv (`sample,image_path`), the README, a copy of the inspection reports.
- The pipeline modules are NOT copied: main.nf uses them from the shared copy
  of grp-cba/nextflow-pipelines on BAND, /nfs/band-agent/nextflow-pipelines (the
  tested version, read-only; modules in modules/embl-bast/<name>/main.nf, the
  tiled segmentation in subworkflows/local/tiled_cellpose_sam_zarr/main.nf).
  Nothing of it is in the user's home or /scratch. write_workflow turns
  `from './modules/...'` and `from './subworkflows/...'` into that full path,
  and links bin/, lib/ and assets/ next to main.nf (Nextflow needs them there).
- One folder for everything: the workflow goes into <folder>/workflow/, the
  results and the README into <folder>.

## Changing main.nf (only when needed)
The example (examples/main.nf) is tested on BAND: convert with
CONVERSION_EUBIBRIDGE, segment with TILED_CELLPOSE_SAM_ZARR, a MoBIE table.
Keep, whatever you change:
- the two `include` lines (as `./modules/...` and `./subworkflows/...`: the tool
  points them at the shared copy)
- the results: `ome-zarr/` (images), `labels/` (one label image per image) and
  `mobie.csv` in params.outdir (check_results and MoBIE depend on them)
- the MoBIE rows with paths relative to the table (Fiji sees /scratch, not /nfs/scratch)
- the segMeta keys passed to TILED_CELLPOSE_SAM_ZARR
Do not use shell variables (`$VAR`) in script blocks.
Not supported yet: 3D tiling, other segmentation models, analysis after
segmentation. Say so instead of improvising.

## Words
- "Scene": one image inside a file with several (LIF, CZI, ...). EuBI-Bridge
  converts every scene into its own OME-Zarr (<sample>_1, <sample>_2, ...).
- "Mosaic": a tile scan; inspect_images reads its tiles unless stitched=true.
