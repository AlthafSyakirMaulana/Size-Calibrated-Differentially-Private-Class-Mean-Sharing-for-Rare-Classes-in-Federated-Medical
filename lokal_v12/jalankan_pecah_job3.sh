#!/bin/zsh
# Pecahan job 3 (9 Desember 2026, 22.05). Job 3 (PathMNIST seed 0-2, notebook tanpa fedsams_la) akan selesai paling akhir
# (±23.20), padahal inti CPU lain kosong. Job 3 dihentikan di tengah seed 1 (log lamanya: 3_pathmnist_0-2/log_bagian1.txt),
# dilanjutkan di foldernya untuk seed 0-1 (run yang sudah tersimpan dilewati), dan seed 2 pindah ke job 10.
# Hasil tidak berubah: RNG tiap run hanya bergantung pada seed, eps, metode, dan algoritma, dan gabung.py membuang duplikat.
# jalankan_paralel_lanjutan.sh hanya menunggu output notebook job 3, jadi output itu baru dibuat setelah job 10 selesai.
cd "${0:A:h}"
E="${0:A:h:h}"
PY="$E/.venv/bin/python"
export OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 FEDSAMS_UKUR_WAKTU=0
GAGAL="CellExecutionError\|Traceback (most recent call last)"

mkdir -p 10_pathmnist_2/hasil
cp 3_pathmnist_0-2/FedSAMS_eksperimen.ipynb 10_pathmnist_2/   # salinan job 3: fedsams_la seed 0-2 sudah di job 9
cp 3_pathmnist_0-2/hasil/hiperparameter_v12.json 10_pathmnist_2/hasil/
ln -sfn "$E/fitur" 10_pathmnist_2/fitur

jalankan() {   # jalankan <folder> <seed> <nama output>
  (cd "$1" && FEDSAMS_DATASET=pathmnist FEDSAMS_SEED="$2" caffeinate -i "$PY" -m nbconvert --to notebook --execute \
     FedSAMS_eksperimen.ipynb --ExecutePreprocessor.timeout=-1 --output "$3" > log.txt 2>&1)
}
jalankan 10_pathmnist_2 2 FedSAMS_eksperimen_hasil.ipynb &
jalankan 3_pathmnist_0-2 0,1 FedSAMS_eksperimen_hasil_bagian2.ipynb &
wait

if [ ! -f 10_pathmnist_2/FedSAMS_eksperimen_hasil.ipynb ] || grep -q "$GAGAL" 10_pathmnist_2/log.txt; then
  echo "CellExecutionError: job 10 gagal, lihat 10_pathmnist_2/log.txt" >> 3_pathmnist_0-2/log.txt   # menghentikan skrip lanjutan
  echo "job 10 gagal"; exit 1
fi
if [ ! -f 3_pathmnist_0-2/FedSAMS_eksperimen_hasil_bagian2.ipynb ] || grep -q "$GAGAL" 3_pathmnist_0-2/log.txt; then
  echo "job 3 bagian 2 gagal"; exit 1
fi
cp 3_pathmnist_0-2/FedSAMS_eksperimen_hasil_bagian2.ipynb 3_pathmnist_0-2/FedSAMS_eksperimen_hasil.ipynb
echo "$(date '+%H:%M') job 3 (seed 0-1) dan job 10 (seed 2) selesai"
