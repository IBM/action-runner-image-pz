#!/bin/bash
set -e  # Exit on any error
set -o pipefail  # Fail if any command in a pipeline fails

CURRENT_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

# shellcheck disable=SC1091
source "${CURRENT_DIR}"/setup_vars.sh
# shellcheck disable=SC1091
source "${CURRENT_DIR}"/run_script.sh
# Configure limits
run_script "${INSTALLER_SCRIPT_FOLDER}/configure-limits.sh" 

# Configure environment
run_script "${INSTALLER_SCRIPT_FOLDER}/configure-environment.sh" "IMAGE_OS" "IMAGE_VERSION" "HELPER_SCRIPTS"

if [[ "$IMAGE_OS" == *"ubuntu"* ]]; then
    # Add apt wrapper to implement retries
    run_script "${INSTALLER_SCRIPT_FOLDER}/configure-apt-mock.sh"
    echo "Setting user ubuntu with sudo privileges"

    # Install Configure apt
    run_script "${INSTALLER_SCRIPT_FOLDER}/configure-apt.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS"

    run_script "${INSTALLER_SCRIPT_FOLDER}/install-apt-vital.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH"

    run_script "${INSTALLER_SCRIPT_FOLDER}/install-apt-common.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH"

    run_script "${INSTALLER_SCRIPT_FOLDER}/configure-dpkg.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH"
elif [[ "$IMAGE_OS" == *"centos"* ]]; then
    # Add apt wrapper to implement retries
    run_script "${INSTALLER_SCRIPT_FOLDER}/configure-yum-mock.sh"
    echo "Setting user ubuntu with sudo privileges"

    # Install Configure apt
    run_script "${INSTALLER_SCRIPT_FOLDER}/configure-dnf.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS"

    run_script "${INSTALLER_SCRIPT_FOLDER}/install-dnf-vital.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH"

    run_script "${INSTALLER_SCRIPT_FOLDER}/install-dnf-common.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH"

    run_script "${INSTALLER_SCRIPT_FOLDER}/configure-dnfpkg.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH" 

fi

# Initialize an empty array for script files
SCRIPT_FILES=()

# Define scripts for each setup type
if [ "$SETUP" == "minimal" ]; then
    # List of scripts to be executed for a minimal setup
    # Note: install-git.sh must come before install-runner-package.sh
    # because configure-runner.sh (called by install-runner-package.sh for ppc64le/s390x) needs git
    SCRIPT_FILES=(
        "install-actions-cache.sh"
        "install-dotnetcore-sdk.sh"
        "install-git.sh"
        "install-git-lfs.sh"
        "install-runner-package.sh"
        "install-github-cli.sh"
        "install-python.sh"
        "install-zstd.sh"
    )
elif [ "$SETUP" == "complete" ]; then
    echo "Starting complete setup for $IMAGE_VERSION"
    if [[ "$IMAGE_VERSION" == "26.04" ]]; then
        # List of scripts to be executed (mirrors images/ubuntu/templates/build.ubuntu-26_04.pkr.hcl)
        # Note: install-git.sh and install-git-lfs.sh must come before install-runner-package.sh
        # because configure-runner.sh (called by install-runner-package.sh for ppc64le/s390x) needs git
        SCRIPT_FILES=(
            "install-ms-repos.sh"
            "install-powershell.sh"
            "install-actions-cache.sh"
            "install-dotnetcore-sdk.sh"
            "install-git.sh"
            "install-git-lfs.sh"
            "install-runner-package.sh"
            "install-azcopy.sh"
            "install-azure-cli.sh"
            "install-azure-devops-cli.sh"
            "install-bicep.sh"
            "install-apache.sh"
            "install-aws-tools.sh"
            "install-clang.sh"
            "install-swift.sh"
            "install-cmake.sh"
            "install-codeql-bundle.sh"
            "install-awf.sh"
            "install-container-tools.sh"
            "install-microsoft-edge.sh"
            "install-gcc-compilers.sh"
            "install-firefox.sh"
            "install-gfortran.sh"
            "install-github-cli.sh"
            "install-google-chrome.sh"
            "install-google-cloud-cli.sh"
            "install-haskell.sh"
            "install-java-tools.sh"
            "install-kubernetes-tools.sh"
            "install-kotlin.sh"
            "install-mysql.sh"
            "install-nginx.sh"
            "install-nvm.sh"
            "install-nodejs.sh"
            "install-copilot-cli.sh"
            "install-bazel.sh"
            "install-php.sh"
            "install-postgresql.sh"
            "install-ruby.sh"
            "install-rust.sh"
            "install-selenium.sh"
            "install-packer.sh"
            "install-vcpkg.sh"
            "install-yq.sh"
            "install-android-sdk.sh"
            "install-pypy.sh"
            "install-python.sh"
            "install-zstd.sh"
            "install-ninja.sh"
        )
    elif [[ "$IMAGE_VERSION" == "24.04" ]]; then
        # List of scripts to be executed
        # Note: install-git.sh and install-git-lfs.sh must come before install-runner-package.sh
        # because configure-runner.sh (called by install-runner-package.sh for ppc64le/s390x) needs git
        SCRIPT_FILES=(
            "install-ms-repos.sh"
            "install-powershell.sh"
            "install-actions-cache.sh"
            "install-dotnetcore-sdk.sh"
            "install-git.sh"
            "install-git-lfs.sh"
            "install-runner-package.sh"
            "install-azcopy.sh"
            "install-azure-cli.sh"
            "install-azure-devops-cli.sh"
            "install-bicep.sh"
            "install-apache.sh"
            "install-aws-tools.sh"
            "install-clang.sh"
            "install-swift.sh"
            "install-cmake.sh"
            "install-codeql-bundle.sh"
            "install-awf.sh"
            "install-container-tools.sh"
            "install-microsoft-edge.sh"
            "install-gcc-compilers.sh"
            "install-firefox.sh"
            "install-gfortran.sh"
            "install-github-cli.sh"
            "install-google-chrome.sh"
            "install-google-cloud-cli.sh"
            "install-haskell.sh"
            "install-java-tools.sh"
            "install-kubernetes-tools.sh"
            "install-miniconda.sh"
            "install-kotlin.sh"
            "install-mysql.sh"
            "install-nginx.sh"
            "install-nvm.sh"
            "install-nodejs.sh"
            "install-copilot-cli.sh"
            "install-bazel.sh"
            "install-php.sh"
            "install-postgresql.sh"
            "install-pulumi.sh"
            "install-ruby.sh"
            "install-rust.sh"
            "install-julia.sh"
            "install-selenium.sh"
            "install-packer.sh"
            "install-vcpkg.sh"
            "install-yq.sh"
            "install-android-sdk.sh"
            "install-pypy.sh"
            "install-python.sh"
            "install-zstd.sh"
            "install-ninja.sh"
        )
    elif [[ "$IMAGE_VERSION" == "22.04" ]]; then
        # List of scripts to be executed
        # Note: install-git.sh and install-git-lfs.sh must come before install-runner-package.sh
        # because configure-runner.sh (called by install-runner-package.sh for ppc64le/s390x) needs git
        SCRIPT_FILES=(
            "install-ms-repos.sh"
            "install-powershell.sh"
            "install-actions-cache.sh"
            "install-dotnetcore-sdk.sh"
            "install-git.sh"
            "install-git-lfs.sh"
            "install-runner-package.sh"
            "install-azcopy.sh"
            "install-azure-cli.sh"
            "install-azure-devops-cli.sh"
            "install-bicep.sh"
            "install-aliyun-cli.sh"
            "install-apache.sh"
            "install-aws-tools.sh"
            "install-clang.sh"
            "install-swift.sh"
            "install-cmake.sh"
            "install-codeql-bundle.sh"
            "install-container-tools.sh"
            "install-firefox.sh"
            "install-microsoft-edge.sh"
            "install-gcc-compilers.sh"
            "install-gfortran.sh"
            "install-github-cli.sh"
            "install-google-chrome.sh"
            "install-google-cloud-cli.sh"
            "install-haskell.sh"
            "install-heroku.sh"
            "install-java-tools.sh"
            "install-kubernetes-tools.sh"
            "install-oc-cli.sh"
            "install-leiningen.sh"
            "install-miniconda.sh"
            "install-mono.sh"
            "install-kotlin.sh"
            "install-mysql.sh"
            "install-mssql-tools.sh"
            "install-sqlpackage.sh"
            "install-nginx.sh"
            "install-nvm.sh"
            "install-nodejs.sh"
            "install-bazel.sh"
            "install-oras-cli.sh"
            "install-php.sh"
            "install-postgresql.sh"
            "install-pulumi.sh"
            "install-ruby.sh"
            "install-rlang.sh"
            "install-rust.sh"
            "install-julia.sh"
            "install-sbt.sh"
            "install-selenium.sh"
            "install-terraform.sh"
            "install-packer.sh"
            "install-vcpkg.sh"
            "install-yq.sh"
            "install-android-sdk.sh"
            "install-pypy.sh"
            "install-python.sh"
            "install-zstd.sh"
            "install-ninja.sh"
        )
    else
        echo "Invalid IMAGE_VERSION value for complete setup. Please set IMAGE_VERSION to contain '22.04', '24.04' or '26.04'."
        exit 1
    fi
else
    echo "Invalid SETUP value. Please set SETUP to 'minimal' or 'complete'."
    exit 1
fi

# Loop through all scripts and execute them
for SCRIPT_FILE in "${SCRIPT_FILES[@]}"; do
    SCRIPT_PATH="${INSTALLER_SCRIPT_FOLDER}/${SCRIPT_FILE}"
    run_script "$SCRIPT_PATH" "DEBIAN_FRONTEND" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH" "IMAGE_FOLDER"
done

# Install and configure snap and lxd unless skipped
if [ "${SKIP_SNAP_LXD:-false}" != "true" ]; then
    run_script "${INSTALLER_SCRIPT_FOLDER}/install-snap.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH" "IMAGE_FOLDER"
    run_script "${INSTALLER_SCRIPT_FOLDER}/install-lxd.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH" "IMAGE_FOLDER"
    run_script "${INSTALLER_SCRIPT_FOLDER}/configure-snap.sh" "HELPER_SCRIPTS" "ARCH"
fi

# Install and configure Incus unless skipped (dir storage, no LVM, in-image preseed)
if [[ "$IMAGE_OS" == *"ubuntu"* ]] && [ "${SKIP_SNAP_INCUS:-false}" != "true" ]; then
    # shellcheck disable=SC2034
    USE_LVM=false
    # shellcheck disable=SC2034
    CONFIG_FILE="${INSTALLER_SCRIPT_FOLDER}/incus_init_container_${ARCH}.yml"
    # Hosts map jobs to 0 1000000 1000000000, so a job only has IDs 0-999999999.
    # The nested range must fit inside that: 1000000 + 999000000 = 1000000000.
    # shellcheck disable=SC2034
    INCUS_IDMAP="1000000:999000000"
    run_script "${INSTALLER_SCRIPT_FOLDER}/install-incus.sh" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH" "USE_LVM" "CONFIG_FILE" "INCUS_IDMAP"
fi

run_script "${INSTALLER_SCRIPT_FOLDER}/install-docker.sh" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH"
    
run_script "${INSTALLER_SCRIPT_FOLDER}/install-pipx-packages.sh" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH"

run_script "${INSTALLER_SCRIPT_FOLDER}/install-homebrew.sh" "DEBIAN_FRONTEND" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH"

# Configure image data
run_script "${INSTALLER_SCRIPT_FOLDER}/configure-image-data.sh" "IMAGE_VERSION" "IMAGEDATA_FILE" "HELPER_SCRIPTS"

# echo 'Rebooting VM...'
# sudo reboot

# The cleanup script is executed after the reboot.
"${INSTALLER_SCRIPT_FOLDER}/cleanup.sh"

# Configure system settings
run_script "${INSTALLER_SCRIPT_FOLDER}/configure-system.sh" "HELPER_SCRIPTS" "INSTALLER_SCRIPT_FOLDER" "ARCH" "IMAGE_FOLDER"
