#!/usr/bin/env bash
set -u
cd "$(dirname "$0")/.."
{
  python3 --version
  ~/ml-ai-venv/bin/python -c "import sklearn; print('scikit-learn', sklearn.__version__)"
  ~/ml-ai-venv/bin/python -c "import numpy, scipy; print('numpy', numpy.__version__, 'scipy', scipy.__version__)"
  ~/ml-ai-venv/bin/python -c "import joblib; print('joblib', joblib.__version__)"
  ~/ml-ai-venv/bin/python -c "import flask; print('flask', flask.__version__)"
  docker --version
  kubectl version --client
  kubectl get nodes
  tofu version
  curl --version | head -1
  jq --version
} 2>&1 | tee TOOL-VERSIONS.txt
~/ml-ai-venv/bin/pip freeze > requirements.txt
