#!/bin/bash

set -e

# Add all config files to this array
CONFIGS=(
    "convnextv2"
    "resnet50"
    "resnet50_gastronet"
    "resnet50_oversampling"
    "resnet50_undersampling"
    "vit"
    "resnet50_focal"
)

for CONFIG in "${CONFIGS[@]}"; do
  echo "Running baseline: ${CONFIG}"

  # Extract config values using yq
  MODEL=$(yq -r '.model' configs/${CONFIG}.yaml)
  BATCH_SIZE=$(yq -r '.batch_size' configs/${CONFIG}.yaml)
  EPOCHS=$(yq -r '.epochs' configs/${CONFIG}.yaml)
  LR=$(yq -r '.lr' configs/${CONFIG}.yaml)
  VAL_SPLIT=$(yq -r '.val_split' configs/${CONFIG}.yaml)
  SAMPLING=$(yq -r '.sampling // "none"' configs/${CONFIG}.yaml)
  GASTRONET=$(yq -r '.gastronet // false' configs/${CONFIG}.yaml)
  LOSS=$(yq -r '.loss // "bce"' configs/${CONFIG}.yaml)


  # Base command
  CMD="python train.py \
    --data_path /app/data \
    --model ${MODEL} \
    --batch_size ${BATCH_SIZE} \
    --epochs ${EPOCHS} \
    --lr ${LR} \
    --val_split ${VAL_SPLIT} \
    --sampling ${SAMPLING} \
    --loss ${LOSS}"

  # Conditionally add --use_gastronet
  if [ "$GASTRONET" = "true" ]; then
    CMD="${CMD} --use_gastronet"
  fi

  echo "Executing command: ${CMD}"
  # Run the command
  eval $CMD

done