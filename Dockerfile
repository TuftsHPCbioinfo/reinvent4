
FROM pytorch/pytorch:2.13.0-cuda12.6-cudnn9-runtime

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1

# Install dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        git ca-certificates libgomp1 python3-venv && \
    rm -rf /var/lib/apt/lists/*

# Create virtual environment, reusing base PyTorch
RUN python -m venv --system-site-packages /opt/venv

ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/opt/venv/bin:${PATH}"

# Download REINVENT4
WORKDIR /opt
RUN git clone --depth 1 \
    https://github.com/MolecularAI/REINVENT4.git

WORKDIR /opt/REINVENT4

# Install REINVENT4 with CUDA 12.6 dependencies
RUN python -m pip install --no-cache-dir . \
    --extra-index-url https://download.pytorch.org/whl/cu126

# Verify installation
RUN python -c "import torch, rdkit; \
print('PyTorch:', torch.__version__); \
print('CUDA:', torch.version.cuda); \
print('RDKit:', rdkit.__version__)" && \
    reinvent --help > /dev/null

ENTRYPOINT ["reinvent"]
CMD ["--help"]
