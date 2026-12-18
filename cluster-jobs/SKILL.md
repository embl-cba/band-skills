---
name: cluster-jobs
description: Whether BAND has a backend or HPC cluster, and running batch jobs with Slurm (sbatch) from a desktop terminal
keywords: cluster, backend, back-end, hpc, slurm, sbatch, srun, squeue, scancel, sacct, batch job, job, submit, queue, compute node, run in the background, long-running
---
# Cluster and batch jobs on BAND

## Is there a backend cluster?
Yes but not a separate one. This BAND (on the de.NBI Cloud in Tübingen) has one Slurm cluster of 8 nodes, and the desktops themselves run on it as Slurm VNC jobs. Each node: 8 CPUs, about 82 GB memory, 1 GPU (Tesla V100, 32 GB); in total 64 CPUs and 8 GPUs, shared by all users' desktops and jobs.

## Batch jobs from a desktop
In a desktop's terminal, Slurm jobs can be submitted to the same cluster of nodes, for work that should run without the desktop. They use the same shared resources as everyone's desktops: ask only for what the job needs.

A job script, e.g. job.sh:

```
#!/bin/bash
#SBATCH -c 4                 # CPUs
#SBATCH --mem=16G            # memory
#SBATCH --time=04:00:00      # time limit (default 1 day)
#SBATCH -o %x-%j.out         # log file, in the folder you submit from
# add  #SBATCH --gres=gpu:1  for a GPU (a job sees a GPU only if it asks for one)
singularity exec -B /scratch:/scratch /vd-containers/<app> <command>
```

- Submit: `sbatch job.sh` (partition batch, the default).
- Watch: `squeue -u $USER`; details afterwards: `sacct -j <jobid>`; cancel: `scancel <jobid>`.
- A job can run on any node: read and write files in the home directory or /scratch/<code>, not /tmp (each node has its own /tmp).
- The software is the same as in the menu: the menu's apps are containers in /vd-containers, run with `singularity exec`; EuBI-Bridge conversions run in a job too (see the skill convert-ome-zarr).
- Jobs and desktops share the 8 GPUs: a job holding a GPU for a long time can keep others from starting a GPU desktop.
