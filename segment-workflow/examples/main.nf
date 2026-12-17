#!/usr/bin/env nextflow
/*
 * Segment the cells in 2D images: convert to OME-Zarr (EuBI-Bridge), segment
 * with tiled Cellpose-SAM, and write a MoBIE table with images and labels.
 *
 *   nextflow run main.nf --convert_only     # step 1: convert, then check in MoBIE
 *   nextflow run main.nf -resume            # step 2: segment (reuses the conversion)
 *
 * images.csv: sample,image_path   (image_path absolute, or relative to the CSV)
 * Results (in --outdir, default: this folder):
 *   ome-zarr/   the converted images
 *   labels/     one label image per input image
 *   mobie.csv   MoBIE collection table (images only after --convert_only)
 */
include { CONVERSION_EUBIBRIDGE } from './modules/embl-bast/eubibridge_single/main.nf'
include { TILED_CELLPOSE_SAM_ZARR } from './subworkflows/local/tiled_cellpose_sam_zarr'

workflow {
    main:
    def csv = file(params.input, checkIfExists: true)

    ch_raw = channel.fromPath(csv)
        .splitCsv(header: true, strip: true)
        .map { row ->
            def image = row.image_path.startsWith('/') ? file(row.image_path) : csv.parent.resolve(row.image_path)
            if (!image.exists()) {
                error "Image not found: ${image}"
            }
            tuple([id: row.sample], image)
        }

    CONVERSION_EUBIBRIDGE(ch_raw)

    // one image file can hold several scenes: then EuBI-Bridge writes several
    // OME-Zarrs, named <sample>_1, <sample>_2, ...
    ch_zarr = CONVERSION_EUBIBRIDGE.out.converted.flatMap { meta, out ->
        def zarrs = out instanceof List ? out : [out]
        zarrs.withIndex().collect { zarr, i ->
            def id = zarrs.size() == 1 ? meta.id : "${meta.id}_${i + 1}"
            tuple([id: id, n_channels: channelCount(zarr)], zarr)
        }
    }

    // segmentation: nothing runs with --convert_only
    ch_to_segment = ch_zarr
        .filter { _meta, _zarr -> !params.convert_only }
        .map { meta, zarr ->
            // tile_size 0 or empty: the pipeline's default (one tile up to 4096 x 4096)
            def tile = params.tile_size ? (params.tile_size as Float) : null
            def segMeta = [
                id: meta.id,
                tile_size_x: tile, tile_size_y: tile, tile_size_z: null,
                tile_overlap: tile && params.tile_overlap ? (params.tile_overlap as Float) : null,
                resolution_level: null,
                x_min: null, x_max: null, y_min: null, y_max: null, z_min: null, z_max: null,
                // as text: a number 0 (channel 0) would count as "not set" with ?:
                segmentation_channels: params.segmentation_channels != null && params.segmentation_channels != ''
                    ? params.segmentation_channels.toString() : null,
                halo: null,
                use_physical_units: false,
            ]
            tuple(segMeta, zarr)
        }

    TILED_CELLPOSE_SAM_ZARR(ch_to_segment, params.label_offset_step, params.multicut_beta)

    // MoBIE: one view per image; a row per channel, plus the labels.
    // Paths relative to the table: Fiji on BAND sees /scratch, not /nfs/scratch.
    ch_image_rows = ch_zarr.flatMap { meta, zarr ->
        (0..<meta.n_channels).collect { c -> "${meta.id},ome-zarr/${zarr.name},OmeZarr,${c},intensity,true,auto" }
    }
    ch_label_rows = TILED_CELLPOSE_SAM_ZARR.out.mask.map { meta, mask ->
        "${meta.id},labels/${mask.name},OmeZarr,,labels,true,"
    }
    ch_table = ch_image_rows.mix(ch_label_rows)
        .collectFile(name: 'mobie.csv', newLine: true, sort: true,
                     seed: 'view,uri,format,channel,type,exclusive,contrast_limits')

    publish:
    images = ch_zarr
    labels = TILED_CELLPOSE_SAM_ZARR.out.mask
    table  = ch_table

    onComplete:
    // the path as Fiji on BAND sees it
    def table = file(params.outdir).toAbsolutePath().normalize().resolve('mobie.csv').toString().replaceFirst('^/nfs/scratch/', '/scratch/')
    log.info "Finished: ${workflow.success ? 'SUCCESS' : 'FAILED'}"
    if (workflow.success) {
        log.info "Open in MoBIE (Fiji: Plugins > MoBIE > Open > Open MoBIE Collection Table...): ${table}"
        if (params.convert_only) {
            log.info "After checking the images: nextflow run main.nf -resume"
        }
    }
}

output {
    images {
        path { _meta, _zarr -> 'ome-zarr' }
    }
    labels {
        path { _meta, _mask -> 'labels' }
    }
    table {
        path '.'
    }
}

// number of channels of an OME-Zarr (zarr v2 or v3): the size of its channel axis
def channelCount(zarr) {
    def json = new groovy.json.JsonSlurper()
    def v3 = zarr.resolve('zarr.json')
    def ms
    def shape
    if (v3.exists()) {
        ms = json.parseText(v3.text).attributes.ome.multiscales[0]
        shape = json.parseText(zarr.resolve("${ms.datasets[0].path}/zarr.json").text).shape
    } else {
        ms = json.parseText(zarr.resolve('.zattrs').text).multiscales[0]
        shape = json.parseText(zarr.resolve("${ms.datasets[0].path}/.zarray").text).shape
    }
    def c = ms.axes.findIndexOf { axis -> axis.type == 'channel' }
    return c < 0 ? 1 : shape[c]
}
