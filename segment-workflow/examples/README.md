The tested reference pipeline (ref2), run on BAND on 2026-12-07..11 with BBBC020
and synthetic images (grp-cba/nextflow-pipelines 3e068cb). write_workflow writes
the nextflow.config for it (the cluster, containers, results folder and the
settings: channel, tile size).
2026-12-16: segmentation_channels is passed as text (channel 0 was ignored as a number with `?:`).
