# Neovim config

Custom neovim configuration.

Based on [nvim-starter-kit](https://github.com/bcampolo/nvim-starter-kit)

## Docker

The image is built with `docker buildx bake` (see `docker-bake.hcl`) and holds
this config with plugins, Mason servers and treesitter parsers pre-installed.

```sh
just bake    # build all targets for linux/amd64 and linux/arm64
just push    # build and push to mebmcd/nvim (needs a clean working copy)
just run     # open nvim from mebmcd/nvim:latest with the current directory at /builds
just shell   # bash in the same image
```
