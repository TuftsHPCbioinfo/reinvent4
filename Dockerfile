
FROM pytorch/pytorch:2.13.0-cuda12.6-cudnn9-runtime

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1

# System dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        git ca-certificates libgomp1 && \
    rm -rf /var/lib/apt/lists/*

# Clone REINVENT4
WORKDIR /opt
RUN git clone --depth 1 \
    https://github.com/MolecularAI/REINVENT4.git

WORKDIR /opt/REINVENT4

# Install REINVENT4 and core dependencies
# Reuse the CUDA-enabled PyTorch supplied by the base image
RUN python -c "import sys; assert sys.version_info >= (3, 11)" && \
    python -m pip install --no-cache-dir . \
        --extra-index-url https://download.pytorch.org/whl/cu126

# Verify installation
RUN python -m pip check && \
    python -c "import torch, rdkit; \
print('PyTorch:', torch.__version__); \
print('CUDA build:', torch.version.cuda); \
print('RDKit:', rdkit.__version__)" && \
    reinvent --help > /dev/null

ENTRYPOINT ["reinvent"]
CMD ["--help"]
