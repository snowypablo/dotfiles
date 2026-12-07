#!/bin/sh

# Load the package functions and version pins before collecting install choices.
for package_installer in "$REPO_ROOT"/packages/*/install.sh; do
  # shellcheck source=/dev/null
  . "$package_installer"
done
