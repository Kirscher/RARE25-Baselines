# RARE25 Challenge Solution - Instructions

This document provides instructions on how to use this repository to train and evaluate models for the RARE25 Challenge.

## Summary of Changes

I have made several improvements to the baseline repository to create a more robust and flexible solution:

1.  **Corrected Evaluation Protocol:** The evaluation script `evaluate.py` now uses the correct `ndbe_multiplier` of 100 (previously 1000) to align with the official RARE25 challenge rules.
2.  **Enhanced Data Augmentation:** The training dataset now uses a stronger set of data augmentations, including random flips, rotations, and color jitter, to improve model generalization and reduce overfitting.
3.  **Implemented Focal Loss:** I have added Focal Loss as an alternative to the standard Binary Cross-Entropy loss. Focal Loss is often more effective in highly imbalanced datasets. You can select it by setting `loss: focal_loss` in a config file.
4.  **Automated Data Download:** The `Dockerfile` has been updated to automatically download the RARE25 dataset from the Hugging Face Hub.
5.  **Improved Configuration:**
    *   All baseline configurations are now included in the `run_baselines.sh` script.
    *   A new configuration `configs/resnet50_focal.yaml` has been added to demonstrate the use of Focal Loss.
    *   Configuration files are now more explicit, with all parameters included.

## How to Run the Solution

The entire workflow is managed through Docker, which ensures a reproducible environment.

### Prerequisites

*   **Docker:** You must have Docker installed on your system.
*   **Hugging Face Account:** You need a Hugging Face account and a **Read Access Token**. You can get a token from your Hugging Face account settings.

### Step 1: Build the Docker Image

1.  **Open a terminal** in the root directory of this project.

2.  **Set your Hugging Face token** as an environment variable (optional, but recommended):
    ```bash
    export HF_TOKEN="your_hf_token_here"
    ```

3.  **Build the Docker image** by running the following command. This command will pass your token to the build process to authorize the dataset download.

    ```bash
    docker build --build-arg HF_TOKEN=$HF_TOKEN -t rare-challenge .
    ```

    *Note: If you did not set the environment variable, you can pass the token directly:*
    ```bash
    docker build --build-arg HF_TOKEN="your_hf_token_here" -t rare-challenge .
    ```

    During this step, the RARE25 dataset will be downloaded from `RARE-25/RARE-25` on the Hugging Face Hub and stored in the `/app/data` directory inside the image.

### Step 2: Run the Experiments

Once the Docker image is built, you can run all the baseline experiments using a single command:

```bash
docker run --rm -v $(pwd)/output:/app/output rare-challenge
```

This command does the following:
*   `docker run`: Starts a new container from the `rare-challenge` image.
*   `--rm`: Automatically removes the container when it finishes.
*   `-v $(pwd)/output:/app/output`: This is a crucial step. It mounts a directory named `output` from your current working directory on your local machine to the `/app/output` directory inside the container. This allows the container to write all its results (logs, trained models, evaluation metrics) back to your local machine.
*   `rare-challenge`: The name of the image to run.

The container will automatically execute the `run_baselines.sh` script, which will train and evaluate all the models defined in the `configs/` directory.

### Step 3: View the Results

After the script finishes, the `output` directory on your local machine will be populated with subdirectories for each experiment. For example, the `output/resnet50_focal` directory will contain:

*   `best_model.pth`: The weights of the best performing model.
*   `config.txt`: A copy of the configuration used for the experiment.
*   `evaluation_metrics.csv`: The final evaluation results on the test set.
*   `predictions.csv`: The raw predictions made by the model on the test set.
*   `resnet50_focal_bootstrap_raw.csv`: The raw metrics from all 1000 bootstrap runs.
*   `resnet50_focal_bootstrap_summary.csv`: The median and 95% confidence intervals for the bootstrap evaluation.
*   `training_log.csv`: A log of the training and validation metrics for each epoch.

You can inspect the `..._bootstrap_summary.csv` files to see the final performance of each model, including the key `PPV@90% Recall` metric.

## How to Customize

*   **Train a different model:** Add a new `.yaml` file to the `configs/` directory with the desired parameters. Then, add the name of your new config file to the `CONFIGS` array in `run_baselines.sh`.
*   **Change the dataset:** If the dataset repository on Hugging Face Hub is different, you can specify it during the build command:
    ```bash
    docker build --build-arg HF_TOKEN=$HF_TOKEN --build-arg DATASET_REPO_ID="new-user/new-repo" -t rare-challenge .
    ```
