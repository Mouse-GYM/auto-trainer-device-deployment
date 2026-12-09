#!/usr/bin/env bash

rsync_args=(
  -av
  # keep --no-perms --chmod=.. *AFTER* -av,
  # this keeps the permission mask set on directories already present on disk.
  --no-perms
  --chmod=ugo=rwX
)

(
  cd ./home-install
  rsync "${rsync_args[@]}" ./ "${HOME}/"
  # NB: keep both trailing "/" in source and target
)
