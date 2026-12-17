---
name: move-data
description: Getting data into or out of BAND - S3 buckets, cloud storage, rclone, Aspera, ownCloud, OMERO, XNAT - and where to keep files
keywords: s3, bucket, upload, download, transfer, copy data, move data, get my data, rclone, aspera, owncloud, nextcloud, omero, xnat, dropbox, google drive, onedrive, sftp, where to keep, scratch
---
# Getting data in and out of BAND

## Where files live
- Home directory (/home/<user>): settings, scripts, small data. Kept between desktops.
- /scratch/<user>: large data and results. Kept between desktops.
- Both are the same on every BAND desktop.

## S3 buckets (object storage)
Applications > Data Access > Mount S3 Buckets:
- choose the S3 type: "EMBL" (s3.embl.de) or "Others" and give the endpoint URL,
- enter the access key and secret key (leave both empty for a public bucket),
- enter the bucket name. The bucket appears as a folder with that name in the home directory.
It is unmounted when the desktop ends. Copy what you work on to /scratch for speed.

## Cloud storage and other servers: rclone
- Rclone GUI (Applications > Data Access > Rclone GUI) opens rclone's web page to set up a remote (S3, Google Drive, Dropbox, OneDrive, SFTP, WebDAV and many more) and copy files.
- In a terminal: `rclone config` to set up a remote, then for example `rclone copy remote:folder /scratch/<user>/folder -P`.

## Other tools (Applications > Data Access)
- Aspera Client: fast transfers to and from Aspera servers (some public archives).
- ownCloud Client: synchronise a folder with an ownCloud or Nextcloud server.
- OMERO Client: browse and download images from an OMERO server (needs that server's login).
- XNAT Desktop: upload to and download from XNAT servers.
- Double Commander (Applications > System Tools): two-pane file manager to copy between home, /scratch and mounted buckets.

## Tips
- Large transfers: copy into /scratch/<user>, and keep the desktop running until they finish.
