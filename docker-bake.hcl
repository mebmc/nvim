variable "CI_COMMIT_SHA" {
  default = ""
  validation {
    condition = can(regex("^[0-9a-f]{40}$", CI_COMMIT_SHA))
    error_message = "CI_COMMIT_SHA must be a full commit hash; run bake through just."
  }
}
variable "CI_COMMIT_BRANCH" { default = "master" }
variable "CI_PROJECT_NAME" { default = "nvim" }
variable "CI_PROJECT_NAMESPACE" { default = "mebmc" }
variable "CI_DEPENDENCY_PROXY_GROUP_IMAGE_PREFIX" { default = "" }
variable "BRANCH_TAG" { default = CI_COMMIT_BRANCH == "master" ? "" : format("z_%s__",  CI_COMMIT_BRANCH) }
variable "REGISTRY_IMAGE" { default = "mebmcd/" }
variable "IMAGE" { default = "nvim" }

target "_common" {
  platforms = [
    "linux/amd64",
    "linux/arm64",
  ]

  args = {
    NEOVIM_VERSION = "0.12.6"
    TREE_SITTER_VERSION = "0.27.2"
    NODE_VERSION = "24"
    PYTHON_VERSION = "3.13"
    UV_VERSION = "0.12.14"
  }
}

group "default" {
  targets = concat(
    CI_COMMIT_BRANCH == "master" ? ["latest"] : [],
    [
      "default",
      "trixie",
    ],
  )
}

target "latest" {
  inherits = ["default"]

  tags = [
    "${REGISTRY_IMAGE}${IMAGE}:latest",
  ]
}

target "default" {
  inherits = ["trixie"]

  tags = [
    "${REGISTRY_IMAGE}${IMAGE}:${CI_COMMIT_BRANCH}",
    "${REGISTRY_IMAGE}${IMAGE}:${BRANCH_TAG}debian",
    "${REGISTRY_IMAGE}${IMAGE}:z__${CI_COMMIT_SHA}",
  ]
}

target "trixie" {
  inherits = ["_common"]

  args = {
    FROM_IMAGE = "debian"
    FROM_TAG = "trixie-slim"
  }

  tags = [
    "${REGISTRY_IMAGE}${IMAGE}:${BRANCH_TAG}trixie",
    "${REGISTRY_IMAGE}${IMAGE}:${BRANCH_TAG}trixie_v${formatdate("YYMMDD_hhmmss", timestamp())}",
  ]
}
