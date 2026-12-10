# FedSAMS: experiment code and results

Code and results for the paper *Size-Calibrated Differentially Private Class-Mean Sharing for Rare Classes in Federated Medical Image Classification* (draft v14).

All notebooks here have already been run, and their outputs are saved in the files. Notebook text and code comments are in Indonesian.

## What is here

| Path | Content |
|---|---|
| `FedSAMS_eksperimen.ipynb` | The one experiment notebook, as run for the final merge, with its outputs. It covers the features, clients, private release, training, hyperparameter search, main runs, membership audit, scaling in K, round times, environment and statistical tests. |
| `lokal_v12/` | The scripts that ran this notebook in parallel jobs on an Apple M2 laptop, together with the executed notebook and log of every job. |
| `FedSAMS_visualisasi.ipynb` | Tables III–VIII, Figs. 2–4 and every number quoted in Section V, all read from `hasil/`. |
| `figures/` | Figs. 2–4 as written by `FedSAMS_visualisasi.ipynb`. |
| `analisis_noise.py` | Noise and bias of the pooled class means (Sections V-B and V-C). It needs the features in `fitur/`. |
| `hasil/` | All results (files `*_v12.*`). |
| `kaggle_v11/` | The Kaggle notebooks of the previous draft. Notebook 1 computed the BloodMNIST and Fed-ISIC2019 features used here. |

## How the results were produced

1. **Features.** The images were encoded once on Kaggle with the frozen DINOv2 ViT-S/14 encoder:
   - BloodMNIST and Fed-ISIC2019 on the CPU, by `kaggle_v11/FedSAMS_1_Althaf_bloodmnist_isic.ipynb` ([althaf22/fedsams-1-althaf-bloodmnist-isic](https://www.kaggle.com/code/althaf22/fedsams-1-althaf-bloodmnist-isic));
   - PathMNIST on a T4 GPU, in an earlier full run of an older version of the notebook whose encoder step is unchanged ([althaf22/tcc-code](https://www.kaggle.com/code/althaf22/tcc-code)). Its encoding time per image, quoted in Section V-E, is in `hasil/lingkungan_v10.json`.

   The feature files (`fitur/*.npz`) are too large for GitHub.
2. **Federated runs.** `lokal_v12/jalankan_paralel.sh`, `jalankan_paralel_lanjutan.sh` and `jalankan_pecah_job3.sh` copy `FedSAMS_eksperimen.ipynb` into one folder per job. They then run it with the environment variables `FEDSAMS_DATASET` and `FEDSAMS_SEED`, at most a few jobs at a time. The random generator of every run depends only on its seed, budget ε, method and FL algorithm, so the split into jobs does not change any result. The jobs were stopped once and resumed with `jalankan_lanjut.sh`; each job skips the runs it has already saved.

   Jobs 1, 2, 3 and 10 ran an earlier copy of the notebook without the method `fedsams_la`. That copy differs from the final notebook only in comments, in the class prior of `fedsams_la` and in the number of seeds of the timing cell, and these jobs ran neither `fedsams_la` nor the timing cell; jobs 6 and 9 ran a copy that trains only `fedsams_la`, with FedAvg, and stops after the main runs. In the logs, the local path of the project folder was removed.
3. **Merge and final run.** `lokal_v12/gabung.py` merges the job outputs into `hasil/`. The notebook then runs once more with `FEDSAMS_UKUR_WAKTU=1`. It skips the runs already done and computes:
   - the membership audit;
   - the round times, on the otherwise idle laptop;
   - the environment record;
   - the statistical tests.

## Datasets

| Data | Official source | Kaggle copy used for the features | License |
|---|---|---|---|
| BloodMNIST and PathMNIST (MedMNIST+, 224 × 224) | [Zenodo record 10519652](https://zenodo.org/records/10519652) | [amirhoseinheidari/medmnist](https://www.kaggle.com/datasets/amirhoseinheidari/medmnist) | CC BY 4.0 |
| Fed-ISIC2019 (ISIC 2019 training set) | [ISIC 2019 challenge](https://challenge.isic-archive.com/data/#2019) | [andrewmvd/isic-2019](https://www.kaggle.com/datasets/andrewmvd/isic-2019) | CC BY-NC 4.0 |

The notebook checks the Kaggle copies against the official releases: it compares the train/val/test image counts of MedMNIST+, and checks that every image in the FLamby split is present. With Internet on, it also downloads two things:
- the Fed-ISIC2019 centers and train/test split from [FLamby at commit `ed9c943`](https://github.com/owkin/FLamby/blob/ed9c943f19236ec4dedb4a3bee30d9316d08e395/flamby/datasets/fed_isic2019/dataset_creation_scripts/train_test_split);
- the DINOv2 ViT-S/14 weights, [`timm/vit_small_patch14_dinov2.lvd142m`](https://huggingface.co/timm/vit_small_patch14_dinov2.lvd142m).

## Running again

- **On Kaggle**, start from `FedSAMS_eksperimen.ipynb`:
  1. Add both Kaggle datasets (*Add Input*), turn *Internet* on, and pick a T4 GPU if one is available.
  2. Set the `DATASET` and `SEED` lines in the settings cell.
  3. Run *Save Version → Save & Run All (Commit)*.
  The first cell explains how to resume after Kaggle's 12-hour limit.
- **Locally**, with the features in `fitur/`: `FEDSAMS_DATASET=bloodmnist FEDSAMS_SEED=0,1 jupyter nbconvert --to notebook --execute FedSAMS_eksperimen.ipynb`. With `FEDSAMS_CEPAT=1`, it runs a three-round check of the code instead.
- `FedSAMS_visualisasi.ipynb` needs pandas, SciPy and matplotlib. Run it from this folder; it writes Figs. 2–4 to `figures/`.

## Results (`hasil/`)

| File | Content |
|---|---|
| `hasil_utama_v12.csv` | Every run: 2,250 runs over 10 seeds, with accuracy, per-class recall, upload bytes, timings and the head-attack scores. |
| `hiperparameter_v12.json` | The chosen learning rate or FedProx coefficient per dataset, method and FL algorithm, with the validation scores of the whole grid. |
| `diagnosis_fednova_v12.json` | Why FedNova uses plain SGD: validation accuracy with momentum, and the range of local steps. |
| `ringkasan_v12.csv` | Mean and standard deviation per setting. |
| `uji_statistik_v12.csv` | Wilcoxon signed-rank tests with the Holm correction, FedSAMS against every other method. |
| `audit_mia_v12.csv`, `uji_audit_v12.csv` | AUC and TPR of the tracing attack per seed and client third, and the tests of smallest against largest third. |
| `waktu_v12.csv`, `lingkungan_v12.json` | Round and pooling times of the final run, and the hardware and software it ran on. |
| `lingkungan_v10.json` | Encoding time per image on the Kaggle T4 (PathMNIST features). |
| `klien_kelas_v12.csv` | Images per client and class (Table III, Fig. 2). |
| `analisis_noise_v12.csv` | Output of `analisis_noise.py`. |
