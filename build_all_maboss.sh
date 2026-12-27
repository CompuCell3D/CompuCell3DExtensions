#!/usr/bin/env bash
set -euo pipefail

# Keep the release matrix in one obvious place.
python_versions=(3.12 3.13 3.14 3.15)


project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
recipe_dir="${project_dir}/conda-recipes/MaBoSS"

if [[ $# -gt 1 ]]; then
    echo "Usage: $0 [conda-root]" >&2
    exit 2
fi

conda_root="${1:-${CONDA_ROOT:-}}"
if [[ -z "${conda_root}" && -n "${CONDA_EXE:-}" ]]; then
    conda_root="$(cd "$(dirname "${CONDA_EXE}")/.." && pwd)"
fi
if [[ -z "${conda_root}" ]] && command -v conda >/dev/null 2>&1; then
    conda_root="$(conda info --base)"
fi
if [[ -z "${conda_root}" ]]; then
    echo 'Could not locate Conda. Pass the Conda root as the first argument or set CONDA_ROOT.' >&2
    exit 1
fi

conda_root="$(cd "${conda_root}" && pwd)"
conda_build="${conda_root}/bin/conda-build"

if [[ ! -x "${conda_build}" ]]; then
    conda_build="$(command -v conda-build || true)"
fi
if [[ -z "${conda_build}" || ! -x "${conda_build}" ]]; then
    echo 'conda-build was not found. Install it in the selected Conda installation.' >&2
    exit 1
fi
if [[ ! -d "${recipe_dir}" ]]; then
    echo "MaBoSS recipe directory not found: ${recipe_dir}" >&2
    exit 1
fi

echo "Conda root: ${conda_root}"
echo "Recipe:    ${recipe_dir}"
echo "Python:    ${python_versions[*]}"

for version in "${python_versions[@]}"; do
    echo "=== Building cc3dext-maboss for Python ${version} ==="
    "${conda_build}" "${recipe_dir}" --python "${version}" -c conda-forge --no-anaconda-upload
done

echo 'All cc3dext-maboss builds completed successfully.'
