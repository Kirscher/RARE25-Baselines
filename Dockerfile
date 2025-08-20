FROM nvcr.io/nvidia/pytorch:25.01-py3

RUN apt-get update && apt-get install -y git
RUN pip install yq huggingface-hub

# --- Hugging Face Hub Dataset Download ---
# The following section downloads the dataset from the Hugging Face Hub.
# You need to have a Hugging Face account and a Read Access Token.
#
# Set your Hugging Face token as a build argument:
# docker build --build-arg HF_TOKEN=your_hf_token -t rare-challenge .
#
# Or, if you have the token in your environment, you can use:
# docker build --build-arg HF_TOKEN=$HF_TOKEN -t rare-challenge .
ARG HF_TOKEN
ENV HUGGING_FACE_HUB_TOKEN=$HF_TOKEN

# Replace with your actual dataset repository ID
ARG DATASET_REPO_ID="RARE-25/RARE-25"

# Download the dataset
RUN huggingface-cli download \
    $DATASET_REPO_ID \
    --repo-type dataset \
    --local-dir /app/data \
    --local-dir-use-symlinks False

# Set working directory
WORKDIR /app

# Install Python dependencies
COPY requirements.txt .
RUN pip install -r requirements.txt

# Copy code
COPY train.py .
COPY evaluate.py .
COPY metrics.py .
COPY utils.py .
COPY dataset.py .
COPY run_baselines.sh .
COPY pretrained . /app/pretrained/

COPY configs/ /app/configs/


# Run training for each baseline
ENV PYTHONPATH="${PYTHONPATH}:/app"
ENTRYPOINT ["/bin/bash", "-c"]
CMD ["./run_baselines.sh"]


