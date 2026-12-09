#!/usr/bin/env bash

rsync_args=(
  -av
  # keep following --no-perms --chmod=.. *AFTER* -av here above,
  # this keeps the permission mask set on directories already present on disk.
  --no-perms
  --chmod=ugo=rwX,Dg+s
  --chown root:root
)

(
  cd ./system-install
  sudo rsync "${rsync_args[@]}" ./ /
  # NB: keep both trailing "/" in source and target
)
