---
name: about-band
description: General information about BAND - what it is, who runs it, accounts and login, desktop limits and hardware, rules (terms of use), home directory policy, courses, user guide, support contact, how to acknowledge BAND in publications
keywords: what is band, backend, hpc, about band, who runs, embl, cesnet, contact, support, help desk, email, phone, user guide, tutorial, video, documentation, account, register, sign up, login, log in, password, limit, how many, how much, maximum, quota, hardware, resources, terms, rules, allowed, commercial, privacy, acknowledge, acknowledgement, cite, citation, publication, paper, funding, course, workshop, teaching, backup, back up, deleted, 3 months, status, maintenance, feedback
---
# About BAND

## What it is
BAND, the Bioimage ANalysis Desktop, is EMBL's platform of cloud desktops for bioimage analysis, used in a web browser: https://band.vm.fedcloud.eu. Each user starts their own Linux desktop (GNOME) with the image-analysis software preinstalled, works there, and the desktop runs on BAND's servers, not on the user's computer. This BAND runs on the CESNET cloud (Czech e-infrastructure).

## Accounts and login
- On the portal's home page: tick that you agree to the Terms of Use and the Privacy Notice, then click LOGIN.
- A new account is created on the first login, wait for the confirmation email (up to about 5 minutes) before using BAND.
- One person, one account: accounts must not be shared.

## Desktops: limits and hardware
- Started in the portal under MY DESKTOPS: choose CPUs, memory, GPU, time and screen size, then Launch.
- Per desktop, at most: 4 CPUs, 40 GB memory, 1 GPU, 14 days (each user chooses what the work needs, less is fine). One desktop at a time per user.
- CPUs, memory, GPU and time are each selected separately. Defaults: 2 CPUs, 4 GB memory, no GPU, 2 days. More than these maximums is not possible for a single desktop; for courses, ask support.
- In total for all users: 10 GPUs (8 NVIDIA Tesla T4 with 16 GB, and 2 RTX 2080 with 8 GB), 120 CPUs, 300 GB memory. A GPU desktop is needed for GPU apps (Cellpose, nnInteractive, ChimeraX).
- Limits can be adapted for courses.
- No separate backend or HPC cluster: desktops and batch jobs (Slurm, submitted from a desktop terminal; skill cluster-jobs) share the same 5 nodes.

## Files
- The home directory and /scratch/<user> stay when a desktop ends.
- BAND's policy: back up the home directory regularly; files older than 3 months will be removed.
- Large data sets: S3 buckets (Mount S3 Buckets) or /scratch; image data as OME-Zarr suits cloud storage best.

## Rules (Terms of Use, short)
Use BAND only through its interfaces; respect its limits (no extra accounts to get around them); no commercial use, no cryptocurrency mining; no guarantee of service or results. The full text and the Privacy Notice are linked on the portal's home page.

## Courses and workshops
Trainers can organise a course on BAND: "Organise a course" on the portal's home page. Desktop limits can be adapted to the number of participants.

## Help
- User guide and video tutorial: linked on the portal's home page ("Please read the user guide, or watch the video tutorial").
- System Status page in the portal: maintenance and the state of the nodes.
- Support: EMBL CBBCS, cbbcssupport@embl.de, +49 6221 387-8677, Monday to Friday 9:00-17:00 (CET).
- BAND Agent (this assistant) runs on the desktop's own GPU; questions and files are not sent anywhere.

## Acknowledging BAND in publications
The Acknowledgement page of the portal (https://band.vm.fedcloud.eu, link at the bottom) gives the full text. In short: BAND is partly funded by the DFG (German Research Foundation) under NFDI 46/1 - 501864659; access to CESNET storage facilities was provided by the project "e-INFRA CZ" (LM2023054); BAND is also supported by EMBL, de.NBI, Euro-BioImaging and EOSC-Life.
