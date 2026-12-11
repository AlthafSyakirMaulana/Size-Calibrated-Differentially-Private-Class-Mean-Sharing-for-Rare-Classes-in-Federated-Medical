# FedSAMS: code and results

Code and results for *Size-Calibrated Differentially Private Class-Mean Sharing for Rare Classes in Federated Medical Image Classification*. The notebooks are in Indonesian and are saved with their outputs.

| Path | Content |
|---|---|
| `FedSAMS_eksperimen.ipynb` | All experiments of Section IV. |
| `FedSAMS_visualisasi.ipynb` | Tables III–VIII, Figs. 2–4 and the numbers in Section V, read from `hasil/`. |
| `analisis_noise.py` | Noise and bias of the pooled class means (Sections V-B, V-C). Needs `fitur/`. |
| `hasil/` | All results. |
| `figures/` | Figs. 2–4. |
| `lokal_v12/` | The parallel jobs on an Apple M2: run scripts, executed notebooks, logs, and `gabung.py`, which merges the jobs into `hasil/`. |
| `kaggle_v11/` | The Kaggle notebook that computed the BloodMNIST and Fed-ISIC2019 features. |

## How the results were made

1. **Features.** Frozen DINOv2 ViT-S/14 on Kaggle. BloodMNIST and Fed-ISIC2019 come from `kaggle_v11/` ([althaf22/fedsams-1-althaf-bloodmnist-isic](https://www.kaggle.com/code/althaf22/fedsams-1-althaf-bloodmnist-isic)). PathMNIST comes from [althaf22/tcc-code](https://www.kaggle.com/code/althaf22/tcc-code), and its encoding time is in `hasil/lingkungan_v10.json`. The feature files (`fitur/*.npz`) are too large for GitHub.
2. **Runs.** `FedSAMS_eksperimen.ipynb` ran in parallel jobs, split by dataset and seed. Each run's random generator depends only on its seed, ε, method and FL algorithm, so the split does not change any result. Some jobs ran an earlier copy of the notebook that differs only in comments and in parts those jobs did not run.
3. **Merge.** `lokal_v12/gabung.py` merged the jobs. The notebook then ran once more with `FEDSAMS_UKUR_WAKTU=1` to compute the audit, round times, environment and statistical tests.

## Data

| Data | Source | Kaggle copy | License |
|---|---|---|---|
| BloodMNIST, PathMNIST (MedMNIST+, 224 × 224) | [Zenodo 10519652](https://zenodo.org/records/10519652) | [amirhoseinheidari/medmnist](https://www.kaggle.com/datasets/amirhoseinheidari/medmnist) | CC BY 4.0 |
| Fed-ISIC2019 (ISIC 2019 training set) | [ISIC 2019](https://challenge.isic-archive.com/data/#2019) | [andrewmvd/isic-2019](https://www.kaggle.com/datasets/andrewmvd/isic-2019) | CC BY-NC 4.0 |

The notebook downloads:
- the Fed-ISIC2019 split from [FLamby, commit `ed9c943`](https://github.com/owkin/FLamby/blob/ed9c943f19236ec4dedb4a3bee30d9316d08e395/flamby/datasets/fed_isic2019/dataset_creation_scripts/train_test_split);
- the encoder weights, [`timm/vit_small_patch14_dinov2.lvd142m`](https://huggingface.co/timm/vit_small_patch14_dinov2.lvd142m).

## Running

- **Kaggle:** add both datasets, turn Internet on, then *Save & Run All*.
- **Locally,** with the features in `fitur/`: `FEDSAMS_DATASET=bloodmnist FEDSAMS_SEED=0,1 jupyter nbconvert --to notebook --execute FedSAMS_eksperimen.ipynb`. Set `FEDSAMS_CEPAT=1` for a three-round code check.
- **Figures:** `FedSAMS_visualisasi.ipynb` needs pandas, SciPy and matplotlib. Run it from this folder.
