#!/bin/bash
. ~/.bashrc

mkdir ~/RCA
cd ~/RCA

MODEL=${MODEL:-"opus"}

echo "[script] download logs from ${ARTIFACTS_URL}"
~/downloader.sh ${ARTIFACTS_URL}

echo "[script] untar logs if any"
find ~/RCA -iname '*.tar.*' -exec sh -c 'file="{}"; tar -xvf $file && rm $file' \;

echo "[script] untar logs if any"
find ~/RCA -iname '*.tar.*' -exec sh -c 'file="{}"; tar -xvf $file && rm $file' \;


echo "[script] unzip logs if any"
find ~/RCA -iname '*.gz' -exec gzip -vd {} \;

echo "[script] find atop logs and convert to text"
find ~/RCA -iname 'atop_????????' -exec sh -c 'file="{}"; atop -p -r $file > $file.preparsed; echo $file' \;

echo "[script] run Agent with the model ${MODEL} and default prompt"
claude --effort high --allow-dangerously-skip-permissions --dangerously-skip-permissions -p --model "${MODEL}" < ~/default_prompt.txt
