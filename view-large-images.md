---
name: view-large-images
description: Viewing big images - microscope files (CZI, LIF, ND2), OME-Zarr, multi-scale or whole-slide images; which app opens which (Fiji, QuPath, BigDataViewer, MoBIE)
keywords: czi, lif, nd2, oib, lsm, microscope file, ome-zarr, omezarr, ome zarr, .zarr, zarr, ngff, whole-slide, whole slide, svs, ndpi, mrxs, large image, big image, huge image, bigdataviewer, mobie, pyramid, multiscale, multi-scale, visualize, visualise, view
---
# Viewing big images on BAND

## Microscope files (CZI, LIF, ND2, OIB, LSM, ...)
- **Fiji** (Applications > Image Analysis > Fiji) opens them with Bio-Formats: File > Import > Bio-Formats, choose the file. In the import options:
  - choose which series (image) to open if the file holds several;
  - tick "Use virtual stack" for big files: planes are read when shown, not all into memory.
- **QuPath** (Applications > Image Analysis > QuPath) for 2D and slide scans (for example Zeiss Axioscan CZI): drag the file into QuPath or File > Open.
- Very big 3D or time-lapse files: convert to OME-Zarr once (skill convert-ome-zarr), then view the OME-Zarr in Fiji with BigDataViewer, which only loads what is on screen.


An OME-Zarr is a folder (name ending in .zarr or .ome.zarr) that holds one image at several resolutions. Open the folder itself, not a file inside it.

## OME-Zarr
- **Fiji** (Applications > Image Analysis > Fiji) opens OME-Zarr versions 0.4 and 0.5. It shows the image in BigDataViewer, which loads only what is on screen, so it works for very large data.
  - In Fiji: File > Import > OME-Zarr... and choose the .zarr folder.
  - More: Plugins > OME-Zarr (open in BigDataViewer or as an ImageJ image).
  - Remote OME-Zarr (a URL): Plugins > OME-Zarr > Paste OME-Zarr URI.
- **QuPath** (Applications > Image Analysis > QuPath) opens OME-Zarr 0.4, not 0.5. Good for 2D images and annotations.
- The napari-based apps on BAND (nnInteractive, Synapse-Net) cannot read OME-Zarr. Convert to TIFF first if one of them is needed (see the convert-ome-zarr skill).

If the user is unsure of the version: the newer 0.5 has a file zarr.json in the folder; 0.4 has .zattrs and .zgroup.

## Other large images
- Whole-slide images (SVS, NDPI, MRXS, large OME-TIFF): QuPath.
- Large 3D stacks: Fiji, Plugins > BigDataViewer, or MoBIE (Plugins > MoBIE) for many images and their segmentations together.
- HDF5 / N5 / Zarr that is not OME: Fiji, File > Import > HDF5/N5/Zarr/OME-NGFF...

## Tips
- Large data belongs in /scratch/<user>, not in the home directory.
- Opening a big image as a normal ImageJ image loads all of it into memory; BigDataViewer does not. If Fiji runs out of memory, start a desktop with more memory in the portal.
